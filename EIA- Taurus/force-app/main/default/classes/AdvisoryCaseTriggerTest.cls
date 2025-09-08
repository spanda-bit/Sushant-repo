@istest(IsParallel=true)
public class AdvisoryCaseTriggerTest {
    @TestSetup
    static void setupData(){
        
        //Add Advisory Service
        Advisory_Services__c project = new 	Advisory_Services__c(Name='Project Test - 01',Status__c = 'Active',Contract_Start_Date__c = Date.Today());
        insert project;
    }

    @isTest
    static void createCase(){
        // Query for an existing RecordType for the Case object.
        Id recordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Case' AND DeveloperName = 'Advisory_Case'].Id;

        Advisory_Services__c project = [SELECT Id FROM Advisory_Services__c LIMIT 1];

        Case advisoryService = new Case(
            RecordTypeId = recordTypeId,
            Advisory_Service__c = project.Id,
			Advisory_Assigned_To__c  = UserInfo.getUserId());

        Test.startTest();
            insert advisoryService;
        Test.stopTest();

        project = [SELECT Id, Advisory_Current_Month_Billable_Hours__c, Advisory_Current_Month_Billable_Minutes__c, Advisory_Total_Billed_Hours__c, Advisory_Total_Billed_Minutes__c FROM Advisory_Services__c LIMIT 1];

        System.assertEquals(null, project.Advisory_Current_Month_Billable_Hours__c, 'Current Month Billable Hours should be zero');
        System.assertEquals(null, project.Advisory_Current_Month_Billable_Minutes__c, 'Current Month Billable Mins should be zero');
        System.assertEquals(null, project.Advisory_Total_Billed_Hours__c, 'Current Total Billed Hours should be zero');
        System.assertEquals(null, project.Advisory_Total_Billed_Minutes__c, 'Current Total Billed Mins should be zero');
        
        
        System.debug('Current Hours: '+project.Advisory_Current_Month_Billable_Hours__c+' Current Mins: '+project.Advisory_Current_Month_Billable_Minutes__c+' Billed Hours: '+project.Advisory_Total_Billed_Hours__c+' Billed Mins: '+project.Advisory_Total_Billed_Minutes__c);
    }

    @isTest
    static void addAdvisoryBilling(){
        // Query for an existing RecordType for the Case object.
        Id recordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Case' AND DeveloperName = 'Advisory_Case'].Id;

        Advisory_Services__c project = [SELECT Id FROM Advisory_Services__c LIMIT 1];
 
        Case advisoryService = new Case(
             RecordTypeId = recordTypeId,
             Advisory_Service__c = project.Id,
			Advisory_Assigned_To__c  = UserInfo.getUserId());
        
        insert advisoryService;

        Test.startTest();
 
            List<Advisory_Billing__c> listBilling = new List<Advisory_Billing__c>();

            listBilling.add(new Advisory_Billing__c(Case__c = advisoryService.Id, Billable_Date__c = Date.today(), Hours_worked__c = 2, Minutes_Worked__c = '30', Work_Description__c = 'Some Description', Work_Done_By__c = UserInfo.getUserId()));

            listBilling.add(new Advisory_Billing__c(Case__c = advisoryService.Id, Billable_Date__c = Date.today(), Hours_worked__c = 5, Minutes_Worked__c = '45', Work_Description__c = 'Some Description - 1', Work_Done_By__c = UserInfo.getUserId()));

            //Making a Billed Record.
            listBilling.add(new Advisory_Billing__c(Case__c = advisoryService.Id, Billable_Date__c = Date.today().toStartOfMonth().addDays(-1), Hours_worked__c = 5, Minutes_Worked__c = '45', Work_Description__c = 'Some Description - 1', Work_Done_By__c = UserInfo.getUserId(), Billed__c = true ));

            if((Integer)Date.today().day() <= 10 ){
                //Making a Previous Month Billable.
                listBilling.add(new Advisory_Billing__c(Case__c = advisoryService.Id, Billable_Date__c = Date.today().toStartOfMonth().addDays(-1), Hours_worked__c = 15, Minutes_Worked__c = '45', Work_Description__c = 'Some Description - 1', Work_Done_By__c = UserInfo.getUserId()));
            }
            
            insert listBilling;

        Test.stopTest();

        project = [SELECT Id, Advisory_Current_Month_Billable_Hours__c, Advisory_Current_Month_Billable_Minutes__c, Advisory_Total_Billed_Hours__c, Advisory_Total_Billed_Minutes__c, Advisory_Previous_Month_Billable_Hours__c, Advisory_Previous_Month_Billable_Minutes__c FROM Advisory_Services__c LIMIT 1];

        System.assertEquals(8, project.Advisory_Current_Month_Billable_Hours__c, 'Current Month Billable Hours is not valid value');
        System.assertEquals(15, project.Advisory_Current_Month_Billable_Minutes__c, 'Current Month Billable Mins is not valid value');
        if((Integer)Date.today().day() <= 10 ){
            System.assertEquals(15, project.Advisory_Previous_Month_Billable_Hours__c, 'Previous Month Billable Hours is not valid value');
            System.assertEquals(45, project.Advisory_Previous_Month_Billable_Minutes__c, 'Previous Month Billable Mins is not valid value');
        }
        System.assertEquals(5, project.Advisory_Total_Billed_Hours__c, 'Current Total Billed Hours is not valid value');
        System.assertEquals(45, project.Advisory_Total_Billed_Minutes__c, 'Current Total Billed Mins is not valid value');     

    }


    @isTest
    static void deleteCase(){
        
        Id recordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Case' AND DeveloperName = 'Advisory_Case'].Id;

        Advisory_Services__c project = [SELECT Id FROM Advisory_Services__c LIMIT 1];

        List<Case> caseList = new List<Case>();

        caseList.add(new Case( RecordTypeId = recordTypeId, Advisory_Service__c = project.Id,Advisory_Assigned_To__c  = UserInfo.getUserId()));
        caseList.add(new Case( RecordTypeId = recordTypeId, Advisory_Service__c = project.Id,Advisory_Assigned_To__c  = UserInfo.getUserId()));

        Test.startTest();
            insert caseList;
            delete caseList;
        Test.stopTest();

        project = [SELECT Id, Advisory_Current_Month_Billable_Hours__c, Advisory_Current_Month_Billable_Minutes__c, Advisory_Total_Billed_Hours__c, Advisory_Total_Billed_Minutes__c FROM Advisory_Services__c LIMIT 1];

        System.assertEquals(0, project.Advisory_Current_Month_Billable_Hours__c, 'Current Month Billable Hours should be zero');
        System.assertEquals(0, project.Advisory_Current_Month_Billable_Minutes__c, 'Current Month Billable Mins should be zero');
        System.assertEquals(0, project.Advisory_Total_Billed_Hours__c, 'Current Total Billed Hours should be zero');
        System.assertEquals(0, project.Advisory_Total_Billed_Minutes__c, 'Current Total Billed Mins should be zero');
    }

}