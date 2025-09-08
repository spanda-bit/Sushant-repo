@isTest(IsParallel=false)
private class AdvisoryBillingBatchBillableTest {

    @TestSetup
    static void makeData(){
        TestDataFactory.createCountry(True);
         //Create Advisory Service
        Advisory_Services__c advisoryServiceRecord= new Advisory_Services__c( Name='Test Advisory', 
                                                                              CurrencyISOCode='EUR', 
                                                                              Advisory_Pricing_Model__c = 'Hourly T&M', 
                                                                              Status__c = 'Active',
                                                                              Contract_Start_Date__c = Date.today());
        insert advisoryServiceRecord;

        Advisory_Services__c advisoryProject = [SELECT Id FROM Advisory_Services__c LIMIT 1];
        //Create the Case before hand.
        Case newCase = new Case(Advisory_Service__c = advisoryProject.Id, Advisory_Assigned_To__c = UserInfo.getUserId());
        newCase.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Advisory_Case').getRecordTypeId();
        insert newCase;

        Case caseRecord = [SELECT Id FROM Case LIMIT 1];

        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 01, 08, 00, 0);
        Date today = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGMT().addDays(5);
        Date previousDate = today.addMonths(-1);
        Date futureDate = today.addMonths(1);
        Date markedAsBilled = today.addMonths(-1).addDays(2);
        System.debug('Current Date: '+today+' previousDate: '+previousDate+' futureDate: '+futureDate+' markedAsBilled: '+markedAsBilled);

        update new User(Id = UserInfo.getUserId(), Advisory_Role__c = 'VP', Country = 'Ireland');

        List<Advisory_Billing__c> testRecords = new List<Advisory_Billing__c>();

        testRecords.add(new Advisory_Billing__c( Case__c = caseRecord.Id, 
                                                 Hours_worked__c = 4, 
                                                 Minutes_Worked__c = '15',
                                                 Billable_Date__c = today,
                                                 Work_Done_By__c = UserInfo.getUserId() ));
        testRecords.add(new Advisory_Billing__c( Case__c = caseRecord.Id, 
                                                 Hours_worked__c = 3, 
                                                 Minutes_Worked__c = '30',
                                                 Billable_Date__c = previousDate,
                                                 Work_Done_By__c = UserInfo.getUserId() ));
        testRecords.add(new Advisory_Billing__c( Case__c = caseRecord.Id, 
                                                 Hours_worked__c = 10, 
                                                 Minutes_Worked__c = '45',
                                                 Billable_Date__c = futureDate,
                                                 Work_Done_By__c = UserInfo.getUserId() ));
        testRecords.add(new Advisory_Billing__c( Case__c = caseRecord.Id, 
                                                 Hours_worked__c = 10, 
                                                 Minutes_Worked__c = '45',
                                                 Billable_Date__c = markedAsBilled,
                                                 Billed__c = true,
                                                 Work_Done_By__c = UserInfo.getUserId() ));

        //Changing the date to 31st so that Billable for Current Month and Billable Until tenth is set to false for all records.
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2023, 12, 31, 10, 00, 0);
        System.debug('Insert Current Date: '+AdvisoryTimezoneConverter.convertToGMTMinus8().dateGMT());
        insert testRecords;

        for (Advisory_Billing__c record : [SELECT Id, Billable_for_Current_Month__c, Billable_Until_Tenth__c, Billable_Date__c, Billed__c FROM Advisory_Billing__c]) {
            System.debug('Id: '+record.Id+' Date: '+record.Billable_Date__c+' Current Month: '+record.Billable_for_Current_Month__c+' Until 10th: '+record.Billable_Until_Tenth__c+' Biiled: '+record.Billed__c);
        }
    }

    @isTest
    static void test1stOfMonth() {
        //Set the timezone as 1st of Jan 2024 so that batch class run properly.
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 01, 08, 00, 0);
        Date today = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGMT().addDays(5);
        Date previousDate = today.addMonths(-1);
        Date futureDate = today.addMonths(1);
        Date markedAsBilled = today.addMonths(-1).addDays(2);

        Test.startTest();
        
        //Call the Schedulable Class.
        String jobName = 'TestAdvisoryBillingBatchBillableJob';
        String cronExpression = '0 0 0 1,11 * ? *'; // This expression triggers at midnight on the 1st and 11th day of every month
        System.schedule(jobName, cronExpression, new AdvisoryBillingBatchBillableScheduler());

        //Call the batch class
        AdvisoryBillingBatchBillable batch = new AdvisoryBillingBatchBillable();
        Database.executeBatch(batch);
                
        Test.stopTest();

        List<Advisory_Billing__c> insertedRecords = [SELECT Id, Billable_for_Current_Month__c, Billable_Until_Tenth__c, Billable_Date__c, Billed__c FROM Advisory_Billing__c];

        for (Advisory_Billing__c record : insertedRecords) {
            if(record.Billable_Date__c == today){
                System.assertEquals(true, record.Billable_for_Current_Month__c, 'Todays Date record should be marked as true Billable for Current Month');
                System.assertEquals(false, record.Billable_Until_Tenth__c, 'Todays date record should not be marked as false for Billable Until Tenth');
            }
            else if(record.Billable_Date__c == previousDate){
                System.assertEquals(false, record.Billable_for_Current_Month__c, 'Back Dated record should be marked as false Billable for Current Month');
                System.assertEquals(true, record.Billable_Until_Tenth__c, 'Back Dated record should not be marked as true for Billable Until Tenth');
            }
            else if(record.Billable_Date__c == futureDate){
                System.assertEquals(false, record.Billable_for_Current_Month__c, 'Future Dated record should be marked as false Billable for Current Month');
                System.assertEquals(false, record.Billable_Until_Tenth__c, 'Future Dated record should not be marked as false for Billable Until Tenth');
            }
            else if(record.Billable_Date__c == markedAsBilled){
                System.assertEquals(false, record.Billable_for_Current_Month__c, 'Billed Record should be marked as false Billable for Current Month');
                System.assertEquals(false, record.Billable_Until_Tenth__c, 'Billed record should not be marked as false for Billable Until Tenth');
                System.assertEquals(true, record.Billed__c, 'Billed record should not be marked as true for Billed');
            }
        }
    }
    @isTest
    static void test11thOfMonth() {
        List<Advisory_Billing__c> recordsToUpdate = new List<Advisory_Billing__c>();
        //Set the timezone as 1st of Jan 2024 so that batch class run properly.
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 01, 08, 00, 0);
        Date today = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGMT().addDays(5);
        Date previousDate = today.addMonths(-1);
        Date futureDate = today.addMonths(1);
        Date markedAsBilled = today.addMonths(-1).addDays(2);
        System.debug('Current Date: '+today+' previousDate: '+previousDate+' futureDate: '+futureDate+' markedAsBilled: '+markedAsBilled);

        //Check what is the current Data
        for (Advisory_Billing__c record : [SELECT Id, Name, Billable_for_Current_Month__c, Billable_Until_Tenth__c, Billable_Date__c, Billed__c FROM Advisory_Billing__c]) {
            if(record.Billable_Date__c == today){
                record.Billable_Date__c = today.addDays(1);
                recordsToUpdate.add(record);
                //Make the today same as billable_date__c so that assert condition runs
                today = today.addDays(1);
            }
            else if(record.Billable_Date__c == previousDate){
                record.Billable_Date__c = previousDate.addDays(1);
                //Make the previousDate same as billable_date__c so that assert condition runs
                previousDate = previousDate.addDays(1);
                //System.debug('Months Between '+record.Billable_Date__c.monthsBetween(systemDate));
                recordsToUpdate.add(record);
            }
            System.debug('CurrentDate: '+today+'Name: '+record.Name+' Billable Date: '+record.Billable_Date__c+' CurrentMonth: '+record.Billable_for_Current_Month__c+' Until10th: '+record.Billable_Until_Tenth__c+' Billed: '+record.Billed__c);
        }
        update recordsToUpdate;

        for (Advisory_Billing__c record : [SELECT Id, Name, Billable_for_Current_Month__c, Billable_Until_Tenth__c, Billable_Date__c, Billed__c FROM Advisory_Billing__c]) {
            System.debug('After update CurrentDate: '+today+'Name: '+record.Name+' Billable Date: '+record.Billable_Date__c+' CurrentMonth: '+record.Billable_for_Current_Month__c+' Until10th: '+record.Billable_Until_Tenth__c+' Billed: '+record.Billed__c);
        }
        Test.startTest();

        //Set the timezone as 11th of Jan 2024
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 11, 10, 00, 0);
        Date systemDate = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGMT();

        //Call the batch class
        AdvisoryBillingBatchBillable batch = new AdvisoryBillingBatchBillable();
        Database.executeBatch(batch);
                
        Test.stopTest();

        List<Advisory_Billing__c> insertedRecords = [SELECT Id, Name, Billable_for_Current_Month__c, Billable_Until_Tenth__c, Billable_Date__c, Billed__c FROM Advisory_Billing__c];

        for (Advisory_Billing__c record : insertedRecords) {
            System.debug('11th Batch completed CurrentDate: '+systemDate+'Name: '+record.Name+' Billable Date: '+record.Billable_Date__c+' CurrentMonth: '+record.Billable_for_Current_Month__c+' Until10th: '+record.Billable_Until_Tenth__c+' Billed: '+record.Billed__c);
            if(record.Billable_Date__c == today){
                System.debug('Today');
                System.assertEquals(true, record.Billable_for_Current_Month__c, 'Todays Date record should be marked as true Billable for Current Month');
                System.assertEquals(false, record.Billable_Until_Tenth__c, 'Todays date record should not be marked as false for Billable Until Tenth');
            }
            else if(record.Billable_Date__c == previousDate){
                System.debug('Previous Date');
                System.assertEquals(false, record.Billable_for_Current_Month__c, 'Back Dated record should be marked as false Billable for Current Month');
                System.assertEquals(false, record.Billable_Until_Tenth__c, 'Back Dated record should not be marked as true for Billable Until Tenth');
            }
            else if(record.Billable_Date__c == futureDate){
                System.debug('Future Day');
                System.assertEquals(false, record.Billable_for_Current_Month__c, 'Future Dated record should be marked as false Billable for Current Month');
                System.assertEquals(false, record.Billable_Until_Tenth__c, 'Future Dated record should not be marked as false for Billable Until Tenth');
            }
            else if(record.Billable_Date__c == markedAsBilled){
                System.debug('Billed Date');
                System.assertEquals(false, record.Billable_for_Current_Month__c, 'Billed Record should be marked as false Billable for Current Month');
                System.assertEquals(false, record.Billable_Until_Tenth__c, 'Billed record should not be marked as false for Billable Until Tenth');
                System.assertEquals(true, record.Billed__c, 'Billed record should not be marked as true for Billed');
            }
        }
    }
    
    @isTest
    static void test1stOfMonthFail() {
        //Set the timezone as 1st of Jan 2024 so that batch class run properly.
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 01, 08, 00, 0);
        Date today = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGMT().addDays(5);
        Date previousDate = today.addMonths(-1);
        Date futureDate = today.addMonths(1);
        Date markedAsBilled = today.addMonths(-1).addDays(2);
        Delete [SELECT Id FROM Advisory_Services__c WHERE Name ='Test Advisory'];
        Test.startTest();
        
        //Call the Schedulable Class.
        String jobName = 'TestAdvisoryBillingBatchBillableJob';
        String cronExpression = '0 0 0 1,11 * ? *'; // This expression triggers at midnight on the 1st and 11th day of every month
        System.schedule(jobName, cronExpression, new AdvisoryBillingBatchBillableScheduler());

        //Call the batch class
        AdvisoryBillingBatchBillable batch = new AdvisoryBillingBatchBillable();
        Database.executeBatch(batch);
        Test.stopTest();
        List<Error_Handling__c > errorRecord = [SELECT Id FROM Error_Handling__c ];
        system.assert(errorRecord.size() > 0);
    }
}