global class GpCrmI_DESEmailInvocable {
    
    private Static string ORG_WIDE_No_Reply = 'Gp NoReply';
    private Static string DES_QUEUE_DEV_NAME = 'DES_Queue';
    private Static string CUSTOM_NOTIFICATION_API_NAME = 'DES_Lead_Notification';
    global class DataWrapper {
        public Id opportunityId;
        public Id leadId;
        public String emailTemplateId;
        public Id contactID;
    }
    
    
    //@invocableMethod(label='Send Notification to DES Team')
    global void sendNotificationToDESTeam (DataWrapper passedData) {
        
        EmailTemplate selectedTemplate = [SELECT Id FROM EmailTemplate WHERE Id =: passedData.emailTemplateId];
        
        Messaging.SingleEmailMessage mailToSend = new Messaging.SingleEmailMessage();
        if(passedData.opportunityId != null){
            mailToSend.setWhatId(String.valueOf(passedData.opportunityId));
            mailToSend.setTargetObjectId(passedData.contactID);
            mailToSend.setToAddresses(new List<String>(getEmailListOfDESTeam(passedData.opportunityId,null)));
        }
        if(passedData.leadId != null){
            mailToSend.setTargetObjectId(passedData.leadId);
            mailToSend.setToAddresses(new List<String>(getEmailListOfDESTeam(null,passedData.leadId)));
        }
        mailToSend.setTemplateID(selectedTemplate.Id);
        
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where DisplayName =:ORG_WIDE_No_Reply ];
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        if ( owea.size() > 0 ) {
            mailToSend.setOrgWideEmailAddressId(owea.get(0).Id);
        }
        
        
        // Send the email and debug results
        Savepoint sp = Database.setSavepoint();
        Messaging.sendEmail(new List<Messaging.Email> { mailToSend });
        Database.rollback(sp);
        
        Messaging.SingleEmailMessage actualMessage = new Messaging.SingleEmailMessage();
        actualMessage.setToAddresses(mailToSend.getToAddresses());
        String htmlBody = mailToSend.getHTMLBody();
        String htmlBodyNew = htmlBody;
        if(passedData.opportunityId != null){
            htmlBodyNew = htmlBody.replace(String.valueOf(passedData.contactID.to15()),String.valueOf(passedData.opportunityId.to15()));
        }
        actualMessage.setHTMLBody(htmlBodyNew);
        actualMessage.setSubject(mailToSend.getSubject());
        actualMessage.setOrgWideEmailAddressId(mailToSend.getOrgWideEmailAddressId());
        Messaging.sendEmail(new List<Messaging.Email> { actualMessage });
        
    }
    
    private static Set<String> getEmailListOfDESTeam(Id oppId,Id leadId){
        Set<Id> userids = new Set<Id>();
        Set<String> desTeamEmailList = new Set<String>();
        Set<String> userIdsToSendBellNotification = new Set<String>();
        For(GroupMember userOfGrouId : [SELECT Id, GroupId, UserOrGroupId FROM GroupMember WHERE group.DeveloperName =: DES_QUEUE_DEV_NAME ]){
            userids.add(userOfGrouId.UserOrGroupId);
        }
        if(oppId != null){
            For(Opportunity oppRecord : [SELECT Id, ownerId from Opportunity WHERE Id =:oppId ]){
                userids.add(oppRecord.ownerId);
            }
        }        
        For(User userRec : [SELECT Id, Email FROM User where Id IN: userids AND (NOT Email LIKE '%.invalid')]){
            desTeamEmailList.add(userRec.Email);
            userIdsToSendBellNotification.add(String.valueOf(userRec.Id));
        }
        if(oppId != null){
            sendBellNotifications(String.valueOf(oppId),userIdsToSendBellNotification);
        }else{
            sendBellNotifications(String.valueOf(leadId),userIdsToSendBellNotification);
        }
        return desTeamEmailList;
    }
    
    public static String checkRecordType(Id recordId) {
        // Get the SObjectType of the record ID
        Schema.SObjectType objectType = recordId.getSObjectType();

        // Determine the type of the recordId based on its SObjectType
        if (objectType == Schema.Lead.SObjectType) {
            return 'Lead';
        } else if (objectType == Schema.Opportunity.SObjectType) {
            return 'Opportunity';
        } else {
            return 'Unknown';
        }
    }
    
    private static void sendBellNotifications(String recordId, Set<String> recipientsIds){
        CustomNotificationType notificationType = 
            [SELECT Id, DeveloperName 
             FROM CustomNotificationType 
             WHERE DeveloperName =: CUSTOM_NOTIFICATION_API_NAME ];
        
        // Create a new custom notification
        Messaging.CustomNotification notification = new Messaging.CustomNotification();

        // Set the contents for the notification
        if(checkRecordType(Id.valueof(recordId)) == 'Opportunity'){
            notification.setTitle('Existing Opp Updated with DES Information');
            notification.setBody('An opportunity that you own, has been updated with DES information. This means that your prospect has completed the DES flow which has added additional details to your opportunity record. Please review the record and follow up accordingly.');
        }else if(checkRecordType(Id.valueof(recordId)) == 'Lead'){
            notification.setTitle('Existing Lead Updated with DES Information');
            notification.setBody('An Existing lead has been updated with DES information.');
        }

        // Set the notification type and target
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(recordId);
        
        // Actually send the notification
        try {
            notification.send(recipientsIds);
        }
        catch (Exception e) {
            System.debug('Problem sending notification: ' + e.getMessage());
        }
    }
}