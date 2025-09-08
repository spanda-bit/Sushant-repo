/**
 * @description       : Mthods create tasks on insertion andd updation of CHU records base supporting team field values.
 * @author            : Manish Kumar
 * @group             :
 * @last created on  : 27 June 2024
 * @last modified by  : --
 * ______________________________________________________________________________________________________________________________________________
 * Modification:
 * Date : 							Author:													Comments::
 * 27 June 2024                     Manish Kumar                                            Initial version of CCA-555
 * ___________________________________________________________________________________________________________________________________________________
 * 
 **/
public with sharing class CustomerHealthUpdateTriggerHandler {
    
    /*
    public static void createTaskUpdate(List<Customer_Health_Update__c> newCHUList, Map<Id,Customer_Health_Update__c> oldCHUMap){
        Map<Id,Customer_Health_Update__c> accountIDCHUMap=new Map<Id,Customer_Health_Update__c>();
        List<String> supportingTeamsValues = new List<String>();
        Map<Id,list<String>> mapOfsupportingTeamsValues = new Map<Id,list<String>>() ;
        Set<Id> chuIds = new Set<Id>();
        //Store supporting team field value
        //Custemer Health Ids
        for(Customer_Health_Update__c ch:newCHUList){
            accountIDCHUMap.put(ch.account__c,ch); 
            supportingTeamsValues = ch.Supporting_Team_Request__c.split(';');
            mapOfsupportingTeamsValues.put(ch.id,ch.Supporting_Team_Request__c.split(';'));
            chuIds.add(ch.id);
        }
      
       List<Task> taskListToCreate=new List<Task>();  
        Map<String,List<Task>> supportingTeamTaskMap=new Map<String,List<Task>>();  
        Map<String,List<Task>> mapOfopenTasksForsupportingTeam=new Map<String,List<Task>>(); 
        // Get Historical task created with only containing subjects from related triggering account
        for(Task t:[select id,subject,Status, WhatId from task where WhatId IN:accountIDCHUMap.keySet() AND WhatId !='' 
                    AND (Subject LIKE '%Global Mobility%' OR Subject LIKE '%Global Services%' OR Subject LIKE '%Marketing%' OR Subject LIKE '%Legal%'
                         OR Subject LIKE '%Payroll%' OR Subject LIKE '%Advisory Services% '
                         OR Subject LIKE '%LSP/LPP%' OR Subject LIKE '%HR Ops%' OR Subject LIKE '%GPST (GP Support Team)%') ORDER BY createdDate DESC])
        {
            if(t.Status !=null && t.Status =='Completed'){
                supportingTeamTaskMap.put(t.Subject,new List<task>{t});
            }else If(t.Status !=null && t.Status !='Completed'){
               mapOfopenTasksForsupportingTeam.put(t.Subject,new List<task>{t}); 
            }
            
        } 
       if(!newCHUList.isEmpty() && !supportingTeamsValues.isEmpty()){
                // check if Supporting Team field is changing and filder if task exist with subjects contains supportingTeam values
                 // Creat Tasks if completed task existsor no task exists ,If not completed Do not create                             
           for(Customer_Health_Update__c chu: [select id,name,account__c,Account__r.name, Supporting_Team_Request__c, Customer_Health__c  
                                          from Customer_Health_Update__c where ID IN:chuIds ]){
             
               for( String ss :  mapOfsupportingTeamsValues.get(chu.id)){
                   String keyString = chu.Customer_Health__c+' '+ chu.Account__r.name +'-' + ss;
                   
                      if(accountIDCHUMap.get(chu.account__c).Supporting_Team_Request__c!=oldCHUMap.get(chu.id).Supporting_Team_Request__c){
                         
                   if(!mapOfopenTasksForsupportingTeam.IsEmpty() && !mapOfopenTasksForsupportingTeam.containsKey(keyString))
                          {
                                Task ntask=new Task();
                                ntask.description='Please add requirements and next steps';
                                ntask.Status='Not Started';
                                ntask.Subject=chu. Customer_Health__c+' '+ chu.Account__r.name +'-' + ss;
                                ntask.WhatId=chu.Account__c;
                                taskListToCreate.add(ntask); 
                          }else if(supportingTeamTaskMap.IsEmpty() && mapOfopenTasksForsupportingTeam.IsEmpty())
                          {
                              	Task ntask=new Task();
                                ntask.description='Please add requirements and next steps';
                                ntask.Status='Not Started';
                                ntask.Subject=chu.Customer_Health__c+' '+ chu.Account__r.name +'-' + ss;
                                ntask.WhatId=chu.Account__c;
                                taskListToCreate.add(ntask); 
                          }         
                   }              
               }             	
           }
           if(!taskListToCreate.isEmpty()){
               insert taskListToCreate;
           }	
        }
    }*/
    public static void createTaskInsert(List<Customer_Health_Update__c> newCHUList){
        Map<Id,Customer_Health_Update__c> accountIDCHUMap=new Map<Id,Customer_Health_Update__c>();
        List<String> supportingTeamsValues = new List<String>();
        Map<Id,list<String>> mapOfsupportingTeamsValues = new Map<Id,list<String>>() ;
        Set<Id> chuIds = new Set<Id>();
        //Store supporting team field value
        //Custemer Health Ids
        for(Customer_Health_Update__c ch:newCHUList){
            accountIDCHUMap.put(ch.account__c,ch); 
            supportingTeamsValues = ch.Supporting_Team_Request__c.split(';');
            mapOfsupportingTeamsValues.put(ch.id,ch.Supporting_Team_Request__c.split(';'));
            chuIds.add(ch.id);
        }      
       List<Task> taskListToCreate=new List<Task>();  
        Map<String,List<Task>> supportingTeamTaskMap=new Map<String,List<Task>>();  
        Map<String,List<Task>> mapOfopenTasksForsupportingTeam=new Map<String,List<Task>>(); 
              // Get Historical task created with only containing subjects from related triggering account
        for(Task t:[select id,subject,Status, WhatId from task where WhatId IN:accountIDCHUMap.keySet() AND WhatId !='' 
                    AND (Subject LIKE '%Global Mobility%' OR Subject LIKE '%Global Services%' OR Subject LIKE '%Marketing%' OR Subject LIKE '%Legal%'
                         OR Subject LIKE '%Payroll%' OR Subject LIKE '%Advisory Services% '
                         OR Subject LIKE '%LSP/LPP%' OR Subject LIKE '%HR Ops%' OR Subject LIKE '%GPST (GP Support Team)%') ORDER BY createdDate DESC])
        {
            if(t.Status =='Completed'){
                supportingTeamTaskMap.put(t.Subject,new List<task>{t});
            }else{
               mapOfopenTasksForsupportingTeam.put(t.Subject,new List<task>{t}); 
            }   
        } 
        String subjectValue='CHU';
       if(!newCHUList.isEmpty() && !supportingTeamsValues.isEmpty()){
          // check if Supporting Team field is changing and filder if task exist with subjects contains supportingTeam values
                 // Creat Tasks if completed task existsor no task exists ,If not completed Do not create                                   
           for(Customer_Health_Update__c chu: [select id,name,account__c,Account__r.name, Supporting_Team_Request__c,Customer_Health__c  
                                          from Customer_Health_Update__c where ID IN:chuIds ]){
                                              
               for( String ss :  mapOfsupportingTeamsValues.get(chu.id)){
                   String keyString = subjectValue +' - '+chu.Customer_Health__c+' - '+ chu.Account__r.name +'-' + ss;
                     if(accountIDCHUMap.get(chu.account__c).Supporting_Team_Request__c!=''){                         
                       /*if(supportingTeamTaskMap !=null && supportingTeamTaskMap.containsKey(ss)){
                              	Task ntask=new Task();
                                ntask.description='Please add requirements and next steps';
                                ntask.Status='Not Started';
                                ntask.Subject='CHU - [CustomerHealth] - '+ chu.Account__r.name +'-' + ss;
                                ntask.WhatId=chu.Account__c;
                                taskListToCreate.add(ntask); 
                          }else if(mapOfopenTasksForsupportingTeam !=null && mapOfopenTasksForsupportingTeam.containsKey(ss) 
                                   ){                                       
                          }else */if(!mapOfopenTasksForsupportingTeam.IsEmpty() && !mapOfopenTasksForsupportingTeam.containsKey(keyString)
                                  ){
                                Task ntask=new Task();
                                ntask.description='Please add requirements and next steps';
                                ntask.Status='Not Started';
                                ntask.ActivityDate=system.Today()+7;
                                ntask.Subject=subjectValue +' - '+chu.Customer_Health__c+' - '+ chu.Account__r.name +'-' + ss;
                                ntask.WhatId=chu.Account__c;
                                taskListToCreate.add(ntask); 
                          }else if(supportingTeamTaskMap.IsEmpty()
                                  && mapOfopenTasksForsupportingTeam.IsEmpty()
                                  ){
                              	Task ntask=new Task();
                                ntask.description='Please add requirements and next steps';
                                ntask.Status='Not Started';
                                ntask.ActivityDate=system.Today()+7;      
                                ntask.Subject=subjectValue +' - '+chu.Customer_Health__c+' - '+ chu.Account__r.name +'-' + ss;
                                ntask.WhatId=chu.Account__c;
                                taskListToCreate.add(ntask); 
                          } 
                   } 
               }  	
           }
           if(!taskListToCreate.isEmpty()){
               insert taskListToCreate;
           }	
        }
    }
}