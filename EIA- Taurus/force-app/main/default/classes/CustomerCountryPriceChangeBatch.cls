/*
    * @description : Link uploaded accounts to country price override
    * Jira Ticket : https://globalization-partners.atlassian.net/browse/EIA-5286
    * @author : Harpreet Singh
    * @date : 26-07-2024
*/
public with sharing class CustomerCountryPriceChangeBatch implements Database.Batchable<sObject>, Database.Stateful {
    public CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper recordList;
    public List<ErrorWrapper> failedRecordsErrors = new List<ErrorWrapper> ();
    public List<Id> successfullRecords = new List<Id>();
    @TestVisible public static List<Account> nonClientAccountList = new List<Account>();
    @TestVisible public static List<Id> unSuccessfullRecords = new List<Id>();
    /* 
     * @description : constructor to get uploaded accountId data using .csv file
	*/
    public CustomerCountryPriceChangeBatch(CustomerCountryPriceChangeController.CustomerCountryPriceChangeWrapper records){
        recordList = records;
    }
    public Database.QueryLocator start(Database.BatchableContext bc) {
        Set<String> accountIdSet = new Set<String>();
        accountIdSet.addAll(recordList.AccountIds);
        String query = 'SELECT Id,Name,Type FROM Account WHERE ID IN: accountIdSet';
        return  Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext bc, List<Account> accountList){
        Set<Account> clientAccountSet = new Set<Account>();
        clientAccountSet = getClientAccounts(accountList);
        if(clientAccountSet.size() > 0){
            List<Customer_Country_Price_Change__c> customerCountryPriceChangeToInsert = new List<Customer_Country_Price_Change__c>();
            List<Customer_Country_Price_Change__c> existingCustomerCountryPriceChange = [SELECT Id FROM Customer_Country_Price_Change__c WHERE Accounts__c IN : clientAccountSet and Country_Price_Override__c =: recordList.CountryPriceOverrideId];
            //skip for these accounts which are already linked, to prevent duplicate record creation
            if(existingCustomerCountryPriceChange.size() <= 0){
                for(Account acc: clientAccountSet){
                    Customer_Country_Price_Change__c customerCountryPriceChange = new Customer_Country_Price_Change__c(
                        Accounts__c = acc.Id,
                        Country_Price_Override__c = recordList.CountryPriceOverrideId,
                        Account_Type__c = acc.Type
                        //Status__c = 'Pending'
                    );
                    customerCountryPriceChangeToInsert.add(customerCountryPriceChange);
                }
                Database.SaveResult[] saveResults = Database.insert(customerCountryPriceChangeToInsert, false);
                handleResult(saveResults,accountList);               
            }
        }
    }
    public void finish(Database.BatchableContext bc){
        sendMailNotification(unSuccessfullRecords,successfullRecords,failedRecordsErrors);      
    }
    /* 
    * @description : return account with Type Client
	*/
    private Set<Account> getClientAccounts(List<Account> accountList){
        Set<Account> clientAccountSet = new Set<Account>();
        for(Account accountRecord : accountList){
            if(accountRecord.Type != 'Client'){
                nonClientAccountList.add(accountRecord);
            }
            else{
                clientAccountSet.add(accountRecord);
            }
        }
        return clientAccountSet;
    }
    /* 
    * @description : handle DML result
	*/
    private void handleResult(Database.SaveResult[] saveResults,List<Account> accountList){
        // Iterate over the save results
        for (Database.SaveResult saveResult : saveResults) {
            if (saveResult.isSuccess()) {
                // Record was successfully inserted
                successfullRecords.add(saveResult.getId());
            } else {
                // Record failed to insert/update
                for(Database.Error err : saveResult.getErrors()) {
                    ErrorWrapper errors = new ErrorWrapper();
                    errors.errorMessage = err.getMessage() +', at fields: '+ err.getFields();
                    errors.accountRecord = accountList[0];
                    failedRecordsErrors.add(errors);
                    unSuccessfullRecords.add(accountList[0].Id);
                }                        
            }
        }
    }
    /* 
    * @description : prepare email body and send email
	*/
    public void sendMailNotification(List<Id> unSuccessfullRecords,List<Id> successfullRecords,List<ErrorWrapper> failedRecordsErrors) {
        
        String body = '<p>Hi,<p><br>'+
                    '<p>The bulk Upload Accounts to Link with "Country Price Override" is completed.</p><br>'+
                    'Please find below Successfull and Unsuccessful Records:<p><br>'+
                    '<b>Successfully linked records: </b>'+successfullRecords.size()+
                    '<br><b>Failed to link: </b>'+unSuccessfullRecords.size();
                    if(unSuccessfullRecords.size() <= 0 && successfullRecords.size() <= 0 && nonClientAccountList.size() <= 0){
                        body+='<br><p>Please check the AccountId\'s, either the accounts are allready linked with the Country Price Override or accounts does not exist.</p>';
                    }
                    if(unSuccessfullRecords.size() > 0){
                        body+='<br><p>Accounts failed to link: </p>';
                        body+= '<table style="width:100%;border:1px solid black;border-collapse: collapse;">'+
                            '<thead>'+
                            '<tr>'+
                            '<th style="width:25%;border:1px solid black;border-collapse: collapse;">AccountId</th>'+
                            '<th style="width:30%;text-align: center;border:1px solid black;border-collapse: collapse;">Account Name</th>'+
                            '<th style="text-align: center;border:1px solid black;border-collapse: collapse;">Fault Message</th>'+
                            '</thead><tbody>';
                        for(ErrorWrapper errorRecord: failedRecordsErrors){
                            body+= '<tr><td style="text-align: center;width:25%;border:1px solid black;border-collapse: collapse;">'+errorRecord.accountRecord.Id+'</td>';
                            body+= '<td style="width:30%;padding-left: 1%;border:1px solid black;border-collapse: collapse;">'+errorRecord.accountRecord.Name+'</td>';
                            body+= '<td style="padding-left: 1%;border:1px solid black;border-collapse: collapse;">'+errorRecord.ErrorMessage+'</td></tr>';
                        }
                        body+= '</tbody></table>';
                    }
                    if(nonClientAccountList.size() > 0){
                        body+='<br><p>The below Accounts Type is not "Client" so these are not linked to Country Price Override: </p>';
                        body+= '<table style="width:100%;border:1px solid black;border-collapse: collapse;">'+
                            '<thead>'+
                            '<tr>'+
                            '<th style="width:40%;border:1px solid black;border-collapse: collapse;">AccountId</th>'+
                            '<th style="text-align: center;border:1px solid black;border-collapse: collapse;">Account Name</th>'+
                            '</thead><tbody>';
                        for(Account accountRecord: nonClientAccountList){
                            body+= '<tr><td style="text-align: center;width:40%;border:1px solid black;border-collapse: collapse;">'+accountRecord.Id+'</td>';
                            body+= '<td style="padding-left: 1%;border:1px solid black;border-collapse: collapse;">'+accountRecord.Name+'</td></tr>';
                        }
                        body+= '</tbody></table>';
                    }
                    body+= '<br><br><br>Thanks';
        
        sendMail(body);
    }
    /* 
    * @description : send email notification to current user
	*/
    public void sendMail(String emailBody){
        List<String> address = new List<String>();
        OrgWideEmailAddress[] salesforceServiceAddress = [select Id from OrgWideEmailAddress where Address = 'salesforce.service@globalization-partners.com'];
        String emailAddress = UserInfo.getUserEmail();
        address.add(emailAddress);
        String subject = 'Customer/Country Price Change Creation Notification';
        String[] toAddresses = address;
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setOrgWideEmailAddressId(salesforceServiceAddress[0].Id);
        mail.setToAddresses(toAddresses);
        mail.setSubject(subject);
        mail.setHTMLBody(emailBody);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
    /* 
    * @description : wrraper class to store faild records
	*/
    public class ErrorWrapper{
        String errorMessage;
        Account accountRecord;
    }
}