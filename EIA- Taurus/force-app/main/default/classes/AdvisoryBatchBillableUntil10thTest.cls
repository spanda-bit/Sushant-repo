/**
 * AdvisoryBatch1stAnd11thOfMonthTest - A Salesforce Test Class
 * This test class brings the code coverage of the AdvisoryBatch1stAnd11thOfMonth Batch Class Note it will execute successfully only if we are between 1st or 11th of the month.
 */
@isTest(IsParallel=false)
private class AdvisoryBatchBillableUntil10thTest {

    @TestSetup
    static void makeData(){
        
        Date startDate = Datetime.newInstanceGmt(2024, 01, 01, 18, 00, 0).dateGMT();
        //Create Advisory Service
        List<Advisory_Services__c> advisoryServiceRecords = new List<Advisory_Services__c>();
        
        advisoryServiceRecords.add(new Advisory_Services__c(
                                        Name='Entity Setup - Test Advisory', 
                                        CurrencyISOCode='EUR', 
                                        Status__c = 'Not Started',
                                        Contract_Start_Date__c = startDate,
                                        Advisory_Pricing_Model__c = 'Fixed Fee'));
        
        advisoryServiceRecords.add(new Advisory_Services__c(
                                        Name='Fixed Priced Documents - Test Advisory', 
                                        CurrencyISOCode='GBP', 
                                        Status__c = 'Not Started',
                                        Contract_Start_Date__c = startDate,
                                        Advisory_Pricing_Model__c = 'Fixed Fee'));
        

        advisoryServiceRecords.add(new Advisory_Services__c(
                                        Name='Hourly T&M - Test Advisory', 
                                        CurrencyISOCode='USD', 
                                        Status__c = 'Not Started',
                                        Contract_Start_Date__c = startDate,
                                        Advisory_Pricing_Model__c = 'Hourly T&M'));
        insert advisoryServiceRecords;
    }
    
    @isTest
    static void testFor1stOfTheMonth(){

        Date startDate = Datetime.newInstanceGmt(2023, 12, 01, 18, 00, 0).dateGMT();
        Advisory_Services__c newRecord = new Advisory_Services__c(Name='Entity Setup - Test Advisory1', 
                                CurrencyISOCode='EUR', 
                                Status__c = 'Active',
                                Contract_Start_Date__c = startDate,
                                Advisory_Pricing_Model__c = 'Fixed Fee',
                                Month_of_Service__c = 1);
        insert newRecord;

        Test.startTest();
        //Call the private method to set a default Datetime value
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 01, 18, 00, 0);

        //Call the Schedulable Class.
        String jobName = 'TestUpdateBillableUntil10thforAdvisoryServices';
        String cronExpression = '0 0 0 1,11 * ? *'; // This expression triggers at midnight on the 1st and 11th day of every month
        System.schedule(jobName, cronExpression, new AdvisorySchedulerBillableUntil10th());

        // Create and execute the batch class
        AdvisoryBatchBillableUntil10th batch = new AdvisoryBatchBillableUntil10th();
        Database.executeBatch(batch);
        Test.stopTest();


        for (Advisory_Services__c record : [SELECT Id, Name, Billable_Until_10th__c, Status__c, Advisory_Pricing_Model__c, Month_of_Service__c FROM Advisory_Services__c]) {
            //System.assertEquals('Active', record.Status__c, 'The Status should be set as Active');
            //System.assertEquals(expected, actual, msg);
            if(record.Name.indexOf('Entity Setup') == 0) {
                System.assertEquals(true, record.Billable_Until_10th__c, 'For Entity Setup Product the Billable should be true');
                if(record.Name.contains('1')){
                    System.assertEquals(2, record.Month_of_Service__c, 'For this product '+record.Name+' the month of service should be 2');
                }
                else{
                    System.assertEquals(1, record.Month_of_Service__c, 'For this product '+record.Name+' the month of service should be 2');
                }
            }
            else if(record.Name.indexOf('Hourly T&M') == 0 || record.Name.indexOf('Fixed Priced Documents') == 0) {
                System.assertEquals(false, record.Billable_Until_10th__c, 'For this Product'+record.Name+' the Billable should be false');
                System.assertEquals(0, record.Month_of_Service__c, 'For this product '+record.Name+' the month of service should be 0');
            }
        }
    }
    
    @isTest
    static void testFor11thOfTheMonth(){

        Date startDate = Datetime.newInstanceGmt(2023, 12, 01, 18, 00, 0).dateGMT();
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 01, 18, 00, 0);
        System.debug('11th: '+AdvisoryTimezoneConverter.convertToGMTMinus8());
        Advisory_Services__c newRecord = new Advisory_Services__c(Name='Entity Setup - Test Advisory1', 
                                CurrencyISOCode='EUR', 
                                Status__c = 'Active',
                                Contract_Start_Date__c = startDate,
                                Advisory_Pricing_Model__c = 'Fixed Fee',
                                Month_of_Service__c = 1);
        insert newRecord;

        
        for (Advisory_Services__c record : [SELECT Id, Name, Contract_Start_Date__c, Billable_Until_10th__c, Status__c, Advisory_Pricing_Model__c, Month_of_Service__c FROM Advisory_Services__c]) {
            record.Status__c = 'Active';
            if (record.Advisory_Pricing_Model__c != 'Hourly T&M' && record.Name.indexOf('Fixed Priced Documents') != 0) {
                System.debug('Name: '+record.Name+' startDate: '+record.Contract_Start_Date__c+' Month of service: '+record.Month_of_Service__c);
                record.Billable_Until_10th__c = true;
                if(record.Name.contains('1')){
                    record.Month_of_Service__c = 2;
                }
                else{
                    record.Month_of_Service__c = 1;
                }

            }
            update record;
        }

        Test.startTest();
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 11, 18, 00, 0);
        AdvisoryBatchBillableUntil10th newBatch = new AdvisoryBatchBillableUntil10th();
        Database.executeBatch(newBatch);
        Test.stopTest();
        

        for (Advisory_Services__c record : [SELECT Id, Name, Contract_Start_Date__c, Billable_Until_10th__c, Status__c, Advisory_Pricing_Model__c, Month_of_Service__c FROM Advisory_Services__c]) {
            System.assertEquals('Active', record.Status__c, 'For this product '+record.Name+' the Status should be set as Active');
            //System.assertEquals(expected, actual, msg);
            if(record.Name.indexOf('Entity Setup') == 0) {
                System.assertEquals(false, record.Billable_Until_10th__c, 'For Entity Setup Product the Billable should be false');
                if(record.Name.contains('1')){
                    System.assertEquals(2, record.Month_of_Service__c, 'For this product '+record.Name+' the month of service should be 2');
                }
                else{
                    System.assertEquals(1, record.Month_of_Service__c, 'For this product '+record.Name+' the month of service should be 2');
                }
            }
            else if(record.Name.indexOf('Hourly T&M') == 0 || record.Name.indexOf('Fixed Priced Documents') == 0) {
                System.assertEquals(false, record.Billable_Until_10th__c, 'For this Product'+record.Name+' the Billable should be false');
                System.assertEquals(0, record.Month_of_Service__c, 'For this product '+record.Name+' the month of service should be 0');
            }
        }

        // Test.startTest();
        // //Call the private method to set a default Datetime value
        // AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 11, 06, 00, 0);
        // AdvisoryBatchBillableUntil10th batch = new AdvisoryBatchBillableUntil10th();
        // Database.executeBatch(batch);
        // Test.stopTest();    
    }
    
    @isTest
    static void testFor1stOfTheMonthFail(){

        Date startDate = Datetime.newInstanceGmt(2023, 12, 01, 18, 00, 0).dateGMT();
        Advisory_Services__c newRecord = new Advisory_Services__c(Name='Entity Setup - Test Advisory1', 
                                CurrencyISOCode='EUR', 
                                Status__c = 'Active',
                                Contract_Start_Date__c = startDate,
                                Advisory_Pricing_Model__c = 'Fixed Fee',
                                Month_of_Service__c = 1);
        insert newRecord;

        Test.startTest();
        //Call the private method to set a default Datetime value
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2024, 01, 01, 18, 00, 0);

        //Call the Schedulable Class.
        String jobName = 'TestUpdateBillableUntil10thforAdvisoryServices';
        String cronExpression = '0 0 0 1,11 * ? *'; // This expression triggers at midnight on the 1st and 11th day of every month
        System.schedule(jobName, cronExpression, new AdvisorySchedulerBillableUntil10th());

        // Create and execute the batch class
        AdvisoryBatchBillableUntil10th batch = new AdvisoryBatchBillableUntil10th();
        batch.failRecord();
        Database.executeBatch(batch);
        Test.stopTest();
        List<Error_Handling__c > errorRecord = [SELECT Id FROM Error_Handling__c ];
        //system.assert(errorRecord.size() > 0);
    }
}