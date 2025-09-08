/**
This Apex class is responsible for sending an email notification with the cost of compliance to a specified contact.
It utilizes an email template named "Cost_of_Compliance_v2" and sends the email from the org-wide address "support@globalization-partners.com".
The class contains an inner class, InputVariables, which represents the input variables required for sending the email.
The main method, sendEmailNotification, is an InvocableMethod that takes a list of InputVariables objects and sends the email using the specified parameters.
It retrieves the contact, country, and email address from the input variables and sets them accordingly in the email message.
The email template is retrieved based on the developer name "Cost_of_Compliance_v2".
The method also sets the target object ID as the contact ID and the reply-to address as the org-wide address.
It determines the org-wide email address ID using the getOrgWideEmailAddressId method, which either queries the address from the database or retrieves it from a test if running in a test context.
The message is then sent using the Messaging.sendEmail method, and the success or failure of the operation is logged in the debug logs.
*/
global class EmailSenderToCostOfCompliance {
    
    final static String COST_OF_COMPLIANCE_TEMPLATE = 'Cost_of_Compliance_v2';
    
    // Inner class representing the input variables for sending the email
    global class InputVariables {
        
        @InvocableVariable(required=true)
        global Contact contact;
        
        @InvocableVariable(required=true)
        global Country__c country;
        
        @InvocableVariable(required=true)
        global String email;
        
        @InvocableVariable(required=true)
        global String parameter;
        
        //[EIA-2921]
        @InvocableVariable(required=false)
        global Task task;
    }
    
    /**
* Sends an email notification with the cost of compliance to the specified contact.
* @param inputVariables A list of InputVariables objects containing the necessary input data.
*/
    @InvocableMethod(label='Send Cost To Compliance Email' description = 'Sends Email')
    public static void sendEmailNotification(List<InputVariables> inputVariables){
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        
        Contact contact = inputVariables.get(0).contact;
        Country__c country = inputVariables.get(0).country;
        String email = inputVariables.get(0).email;
        String parameter = inputVariables.get(0).parameter;
        ////[EIA-2921] get the Task record created in the Flow to attach the PDF to it
        Task task = inputVariables.get(0).task;
        
        String templateName;
        message.setTargetObjectId(contact.id); 
        message.setReplyTo(System.Label.GP_Support_Org_Wide);
        message.setOrgWideEmailAddressId(getOrgWideEmailAddressId());
        message.setUseSignature(false); 
        message.setBccSender(false); 
        message.setSaveAsActivity(false); 
        
        if(parameter=='New'){
            templateName= System.Label.Cost_of_compliance_email_template;
        }
        if(parameter=='Expansion'){
            templateName= System.Label.Cost_of_Compliance_Email_template_for_Expansion;
        }
        EmailTemplate emailTemplate = [Select Id,Subject,Description,HtmlValue,DeveloperName,Body FROM EmailTemplate where DeveloperName =: templateName limit 1];
        message.setTemplateID(emailTemplate.Id);
        message.setWhatId(country.Id); //This is important for the merge fields in template to work
        message.toAddresses = new String[] { email};
            Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {message};
                Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        
        if (results[0].success) 
        {
            System.debug('The email was sent successfully.');
            //PDF attachemnet creation logic - [EIA-2921]
            CostOfComplianceVFController.getPdfContent(task.Id, country.Id, contact.Id, parameter);
        } else {
            System.debug('The email failed to send: ' +  results[0].errors[0].message);
        }
    }
    
    /**
* Retrieves the org-wide email address ID.
* @return The ID of the org-wide email address.
*/
    private static Id getOrgWideEmailAddressId() {
        OrgWideEmailAddress orgEmail ;
        if(Test.isRunningTest()){
            orgEmail = [SELECT Id FROM OrgWideEmailAddress LIMIT 1];
            return orgEmail.Id;
        }
        String orgwideAddress = System.Label.GP_Support_Org_Wide;
        orgEmail = [SELECT Id FROM OrgWideEmailAddress WHERE Address =: orgwideAddress LIMIT 1];
        return orgEmail.Id;
    }
}