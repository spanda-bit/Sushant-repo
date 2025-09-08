@isTest(IsParallel=false)
private class AdvisoryBillingTriggerHandlerTest {

    @TestSetup
    static void makeData(){
        TestDataFactory.createCountryByCurrencyIsoCode('Ireland', 'EUR');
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
    }

    @isTest
    static void testRecordInsertion(){
        // Create test data (Advisory_Billing__c records)
        List<Advisory_Billing__c> testRecords = new List<Advisory_Billing__c>();
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 01, 08, 00, 0);
        Date today = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGMT();
        Date previousDate = today.addMonths(-1);
        Date futureDate = today.addMonths(1);
        System.debug('Current Date: '+today+' previousDate: '+previousDate+' futureDate: '+futureDate);

        Case caseRecord = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();
        update new User(Id = UserInfo.getUserId(), Advisory_Role__c = 'VP', Country = 'Ireland');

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

        insert testRecords;
        Test.stopTest();

        List<Advisory_Billing__c> insertedRecords = [SELECT Id, Billable_for_Current_Month__c, Billable_Until_Tenth__c, Billable_Date__c FROM Advisory_Billing__c];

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
        }
    }

    @isTest
    static void testRecordUpdate(){
        // Create test data (Advisory_Billing__c records)
        List<Advisory_Billing__c> testRecords = new List<Advisory_Billing__c>();
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 01, 08, 00, 0);
        Date today = AdvisoryTimezoneConverter.convertToGMTMinus8().dateGMT();
        Date previousDate = today.addMonths(-1);
        Date futureDate = today.addMonths(1);

        Case caseRecord = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();
        update new User(Id = UserInfo.getUserId(), Advisory_Role__c = 'VP', Country = 'Ireland');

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

        //Insert the Advisory Billing records.
        insert testRecords;

        // Query all Advisory Billing records
        List<Advisory_Billing__c> insertedRecords = [SELECT Id, Billable_for_Current_Month__c, Billable_Until_Tenth__c, Billable_Date__c FROM Advisory_Billing__c];
        
        //Update the Advisory Billing Records.
        for (Advisory_Billing__c record : insertedRecords) {
            
            if( !record.Billable_for_Current_Month__c && !record.Billable_Until_Tenth__c){
                //As this record date is future date make it of previous date
                record.Billable_Date__c = previousDate;
            }
            else if(record.Billable_for_Current_Month__c){
                //As this record date is todays date make it of the future date.
                record.Billable_Date__c = futureDate;
            }
            else if(record.Billable_Until_Tenth__c){
                //As this record date is previous date make it of today date.
                record.Billable_Date__c = today;
            }
        }

        update insertedRecords;
        
        
        Test.stopTest();

        List<Advisory_Billing__c> updatedRecords = [SELECT Id, Billable_for_Current_Month__c, Billable_Until_Tenth__c, Billable_Date__c FROM Advisory_Billing__c];

        for (Advisory_Billing__c record : updatedRecords) {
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
        }
    }
}