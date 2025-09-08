/**
 * @description       : Mthods create tasks on insertion andd updation of CHU records base supporting team field values.
 * @author            : Manish Kumar
 * @group             :
 * @last created on  : 27 June 2024
 * @last modified by  : --
 * ______________________________________________________________________________________________________________________________________________
 * Modification:
 * Date :                           Author:                                                 Comments::
 * 27 June 2024                     Manish Kumar                                            Initial version of CCA-555
 * ___________________________________________________________________________________________________________________________________________________
 * 
 **/

trigger CustomerhealthUpdateTrigger on Customer_Health_Update__c (after insert) {
    
    if(trigger.isAfter){
        List<Customer_Health_Update__c> chuList=new List<Customer_Health_Update__c>();
        if(trigger.isInsert){
            for(Customer_Health_Update__c ch:trigger.new){
                If(ch.Supporting_Team_Request__c!=null){
                 chuList.add(ch);   
                }   
            }
            if(!chuList.IsEmpty()){
                system.debug(chuList.size());
            CustomerHealthUpdateTriggerHandler.createTaskInsert(chuList);
            }
        } /*else if(trigger.isUpdate){
            List<Customer_Health_Update__c> customerHealthList=new List<Customer_Health_Update__c>();
            for(Customer_Health_Update__c c: Trigger.new){
                if((c.Customer_Health__c=='Red' ||c.Customer_Health__c=='Yellow') && c.Supporting_Team_Request__c!=null){
                    customerHealthList.add(c);
                }
            }
            if(!customerHealthList.IsEmpty()){
            CustomerHealthUpdateTriggerHandler.createTaskUpdate(customerHealthList, trigger.oldMap);
            }*/
        }
    }