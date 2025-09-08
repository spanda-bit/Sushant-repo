/**
Created By: Sonali Muralidharan
Created Date: 13/09/2023
JIRA Task: [EIA-2921] Add Cost of Compliance details to Auto-created Task
Purpose: The future method gets invoked from the EmailSenderToCostOfCompliance Class
It passes the attributes required by the costOfComplianceVC Visualforce Component
The attributes from the class are passed on to the costOfComplianceVF Visualforce Page which gets rendedred as PDF
The rendered PDF format is insered as an attachment to the parent Record (Task)
*/
public class CostOfComplianceVFController {
    
    public Id contactId {get;set;}
    public Id countryId {get;set;}
    public String countryName {get;set;}
    public String parameter {get;set;}
    
    public CostOfComplianceVFController(){
        countryName = ApexPages.CurrentPage().getParameters().get('countryName');
        contactId = ApexPages.CurrentPage().getParameters().get('contactId');
        countryId = ApexPages.CurrentPage().getParameters().get('countryId');
        parameter = ApexPages.CurrentPage().getParameters().get('parameter');
    }
    
    @future(callout=true)
    public static void getPdfContent(Id taskId, Id countryId, Id contactId, String parameter){
        
        Blob pdfContent;
        Task task = [SELECT Id, OwnerId FROM Task WHERE Id = :taskId];
        Country__c country = [SELECT Id, Name FROM Country__c WHERE Id = :countryId];
        Contact contact = [SELECT Id FROM Contact WHERE Id=:contactId];
        
        PageReference vfPage = new PageReference('/apex/costOfComplianceVF');
        vfPage.getParameters().put('countryId',country.Id);
        vfPage.getParameters().put('countryName',country.Name);
        vfPage.getParameters().put('contactId',contact.Id);
        vfPage.getParameters().put('parameter',parameter);
        
        if(Test.isRunningTest()) { 
  			pdfContent = blob.valueOf('Unit.Test');
		}
        else{
        	pdfContent = vfPage.getContentAsPDF();
        }
        
        Attachment att = new Attachment();
        att.Body = pdfContent;
        att.Name = 'Note_' + System.now().format('yyyy_MM_dd_hh_mm_ss') + '.pdf';
        att.parentId = task.Id;
        att.OwnerId = task.OwnerId;
        
        try{
            insert att;
        }catch (Exception e){
            System.debug('Error in creating a PDF '+ e.getMessage());
        }
        
    }
    
}