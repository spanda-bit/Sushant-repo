@IsTest(IsParallel=true)
public class CustomerHealthUpdateTriggerHandlerTest {
    
    @TestSetUp
    static void setUp(){
        Country__c country = TestDataFactory.createCountryByCurrencyIsoCode('Albania', 'EUR');
    }
    
    @IsTest
    static void testMethod1() {
        Account acc=new Account();
        acc.Name='Test Account';
        acc.BillingCountry='Albania';
        Insert acc;
        
        List<Customer_Health_Update__c> customerHealthList=new List<Customer_Health_Update__c>();
        Customer_Health_Update__c ch=new Customer_Health_Update__c();
        ch.Customer_Health__c='Yellow';
        ch.Opportunity_Trigger__c='FTL/backfill';
        ch.Opportunity_Level__c='Medium';
        ch.Supporting_Team_Request__c='Legal';
        ch.Opportunity_Countries__c='Albania';
        ch.Risk_Trigger__c='Financial';
        ch.Risk_Sub_Trigger__c='Benefits';
        ch.Risk_Level__c='Low';
        ch.Countries_at_Risk__c='Albania';
        ch.PoP_Count_at_Risk__c='28';
        ch.Sum_of_PoP_Count__c=29;
        ch.Account__c=acc.Id;
        customerHealthList.add(ch);
        Insert customerHealthList;
        
        Map<Id,Customer_Health_Update__c> customerHealthmap=new Map<Id,Customer_Health_Update__c>();
        customerHealthmap.put(ch.Id,ch);
        
        List<Customer_Health_Update__c> customerHealthListUpdate=new List<Customer_Health_Update__c>();
        ch.Customer_Health__c='Red';
        ch.Risk_Level__c='High';
        string values = 'Payroll;Marketing;HR Ops;Advisory Services;GPST (GP Support Team);LSP/LPP;Legal';
        ch.Supporting_Team_Request__c=values;
        String[] supportingValue=ch.Supporting_Team_Request__c.split(';');
        system.debug('supportingValue '+supportingValue);
        customerHealthListUpdate.add(ch);
        Update customerHealthListUpdate;
        
        Task taskList=new Task();
        List<Task> ntaskList=new List<Task>();
        Task ntask= new Task();
        ntask.description='Please add requirements and next steps';
        ntask.Status='Not Started';
        ntask.Subject='CHU - [CustomerHealth] - '+ acc.Name +'-' +supportingValue[0] ;
        ntask.WhatId=acc.Id;
        ntask.status='In Progress';
        ntaskList.add(ntask);
        
        Task ntask1= new Task();
        ntask1.description='Please add requirements and next steps';
        ntask1.Status='Not Started';
        ntask1.Subject='CHU - [CustomerHealth] - '+ acc.Name +'-' +supportingValue[1] ;
        ntask1.WhatId=acc.Id;
        ntask1.status='Completed';
        ntaskList.add(ntask1);
        
        Task ntask2= new Task();
        ntask2.description='Please add requirements and next steps';
        ntask2.Status='Not Started';
        ntask2.Subject='CHU - [CustomerHealth] - '+ acc.Name +'-' +supportingValue[2] ;
        ntask2.WhatId=acc.Id;
        ntask2.status='Not Started';
        ntaskList.add(ntask2);
        
        Task ntask3= new Task();
        ntask3.description='Please add requirements and next steps';
        ntask3.Status='Not Started';
        ntask2.Subject='CHU - [CustomerHealth] - '+ acc.Name +'-' +supportingValue[3] ;
        ntask3.WhatId=acc.Id;
        ntask3.status='In Progress';
        ntaskList.add(ntask3);
        
        Task ntask4= new Task();
        ntask4.description='Please add requirements and next steps';
        ntask4.Status='Not Started';
        ntask4.Subject='CHU - [CustomerHealth] - '+ acc.Name +'-' +supportingValue[3] ;
        ntask4.WhatId=acc.Id;
        ntask4.status='In Progress';
        ntaskList.add(ntask4);
        Task ntask5= new Task();
        ntask5.description='Please add requirements and next steps';
        ntask5.Status='Not Started';
        ntask5.Subject='CHU - [CustomerHealth] - '+ acc.Name +'-' +supportingValue[3] ;
        ntask5.WhatId=acc.Id;
        ntask5.status='In Progress';
        ntaskList.add(ntask5);
        Insert ntaskList;

        system.Test.startTest();
        CustomerHealthUpdateTriggerHandler.createTaskInsert(customerHealthList);
        //CustomerHealthUpdateTriggerHandler.createTaskUpdate(customerHealthListUpdate,customerHealthmap);
        system.Test.stopTest();
    }
    
}