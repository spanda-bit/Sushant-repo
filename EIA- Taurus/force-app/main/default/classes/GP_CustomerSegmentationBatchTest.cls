@isTest
public class GP_CustomerSegmentationBatchTest {
    @TestSetup
    static void testSetupData() {
        Id standardPricebookId = Test.getStandardPricebookId();
        List<Account> accList = new List<Account>();
        Account acc = TestDataFactory.createAccount(
            'Acc ' + GpCrmI_FakeDataGenerator.getRandomString(8),
            'USD',
            'Enterprise',
            false
        );    
        accList.add(acc);
        Account acc2 = TestDataFactory.createAccount(
            'Acc Test' + GpCrmI_FakeDataGenerator.getRandomString(8),
            'USD',
            'Enterprise',
            false
        );   
        accList.add(acc2);
        Insert accList;
        List<Customer_Segmentation__c> csList = new List<Customer_Segmentation__c>();
        Customer_Segmentation__c  cs= new Customer_Segmentation__c();
        cs.Partner_Referral__c ='Yes';
        cs.Complexity__c ='Low';
        cs.Active_EOR__c  =1;
        cs.Recurring_Revenue__c  =490;
        cs.Pricing_Model__c='Enterprise'; 
        cs.Account__c =acc.id;
        cs.Segmentation_Expiry_Date__c =Date.today().addDays(-2);
        csList.add(cs);
        Customer_Segmentation__c  cs2= new Customer_Segmentation__c();
        cs2.Partner_Referral__c ='Yes';
        cs2.Complexity__c ='Low';
        cs2.Active_EOR__c  =1;
        cs2.Recurring_Revenue__c  =490.00;
        cs2.Pricing_Model__c='Enterprise';
        cs2.Segmentation_Expiry_Date__c =Date.today().addDays(-2);
        cs2.Account__c =acc2.id;
        csList.add(cs2);
        insert csList;
        
        Product2 testProduct = new Product2(
            Name = 'Test Product ' + GpCrmI_FakeDataGenerator.getRandomString(8),
            ProductCode = 'SERVICE_FEE_BASE',
            IsActive = true
        );
        insert testProduct;
        
        PricebookEntry standardPricebookEntry = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
            Product2Id = testProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        insert standardPricebookEntry;
        
        Pricebook2 testPricebook = new Pricebook2(Name = 'Universal Price Book');
        insert testPricebook;
        
        PricebookEntry testPricebookEntry = new PricebookEntry(
            Pricebook2Id = testPricebook.Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        insert testPricebookEntry;
        
        Contact contact = new Contact(
            LastName = GpCrmI_FakeDataGenerator.getRandomString(8),
            FirstName = GpCrmI_FakeDataGenerator.getRandomString(8),
            Email = GpCrmI_FakeDataGenerator.getRandomEmail()
        );
        contact.AccountId = acc.Id;
        contact.Title = 'Tester';
        contact.MailingCountry = 'United States';
        contact.MailingState = 'New York';
        contact.Phone = '1290456739';
        contact.Mobile_Phone__c = '7585367891';
        insert contact;
        Opportunity opp = OpportunityTest.getOpportunity(acc.Id, testPricebook.Id, contact.Id);
        opp.CloseDate = Date.today().addMonths(-6);
        insert opp;
        acc.First_Closed_Won_Opportunity__c =opp.id;
        update acc;
        
    }
    @IsTest
    static void calculateAccountSegmentFrmCS() {
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Active_EOR__c',0,2,'', 0, true)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Complexity__c', 0,0, 'Low', 1 , false)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Partner_Referral__c',0,0, 'Yes', 1 ,false)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Pricing_Model__c', 0,0,'Enterprise', 3 ,false)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Recurring_Revenue__c',0,500,'', 1,true)
        );
        Test.startTest();
        GP_CustomerSegmentationBatch batch = new GP_CustomerSegmentationBatch();
        Database.executeBatch(batch);
        Test.stopTest();
        Account accRec = [SELECT First_Closed_Won_Opportunity__r.CloseDate,Segmentation_Score__c,Account_Segment_Formula__c FROM Account where First_Closed_Won_Opportunity__c!=null LIMIT 1];
        System.assertEquals(6, accRec.Segmentation_Score__c, 'Expect 6 points based on the config.');
        
    }
    
    @IsTest
    static void ScheduleAccountSegmentBatch() {
        Test.startTest();
        GP_CustomerSegmentationScheduler scheCSBatch = new GP_CustomerSegmentationScheduler(); 
        //String CRON_EXP  ='0 0 10 12/3 0';
        String CRON_EXP ='0 48 * * * ?';  
        String jobId  = System.schedule('Schedule to update Account segment', CRON_EXP,scheCSBatch);
        
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered,NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        Test.stopTest();
        
    }
    
    public static Segmentation_Setting__mdt getActiveSegmentationSetting(
        String field,
        Decimal minVal,
        Decimal maxVal,
        String feidlValue,
        Decimal points,
        Boolean useContainsOperator
    ) {
        return new Segmentation_Setting__mdt(
            Active__c = true,
            Opportunity_Field__c = field,
            MinValue__c  = minVal,
            MaxValue__c  = maxVal,
            Points__c = points,
            Field_Value__c  = feidlValue,
            isDynamicSegmentaion__c  = true,
            Comparison_Operator__c = useContainsOperator
            ? CustomerSegmentationService.COMPARISON_OPERATOR.IN_BETWEEN.name()
            : CustomerSegmentationService.COMPARISON_OPERATOR.EQUALS_IGNORE_CASE.name()
            
        );
    }
        @IsTest
    static void calculateAccountSegmentFrmCSTestException() {
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Active_EOR__c',0,2,'', 0, true)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Complexity__c', 0,0, 'Low', 1 , false)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Partner_Referral__c',0,0, 'Yes', 1 ,false)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Pricing_Model__c', 0,0,'Enterprise', 3 ,false)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Recurring_Revenue__c',0,500,'', 1,true)
        );
        list<Account> acc =[select id from account];
        system.debug('acc>>>'+acc);
        acc[0].Orientation_Complete__c ='No';
        acc[0].Onboarding_Completed__c  =system.today();
        acc[0].BillingCountryCode='CO';
        //update acc[0];
        Customer_Segmentation__c  cs3= new Customer_Segmentation__c();
        cs3.Partner_Referral__c ='Yes';
        cs3.Complexity__c ='Low';
        cs3.Active_EOR__c  =1;
        cs3.Recurring_Revenue__c  =490.00;
        cs3.Pricing_Model__c='Enterprise';
        cs3.Segmentation_Expiry_Date__c =Date.today().addDays(-2);
        cs3.Account__c =acc[0].id;
        insert cs3;
        Customer_Segmentation__c  cs= new Customer_Segmentation__c();
        cs.Partner_Referral__c ='Yes';
        cs.Complexity__c ='Low';
        cs.Active_EOR__c  =1;
        cs.Recurring_Revenue__c  =490.00;
        cs.Pricing_Model__c='Enterprise';
        cs.Segmentation_Expiry_Date__c =Date.today().addDays(-2);
        cs.Account__c =acc[0].id;
        insert cs;
        Test.startTest();
        GP_CustomerSegmentationBatch batch = new GP_CustomerSegmentationBatch();
        Database.executeBatch(batch);
        Test.stopTest();
        Account accRec = [SELECT First_Closed_Won_Opportunity__r.CloseDate,Segmentation_Score__c,Account_Segment_Formula__c FROM Account where First_Closed_Won_Opportunity__c!=null LIMIT 1];
        System.assertEquals(null, accRec.Segmentation_Score__c, 'Expected expection for duplicate id config.');
        
    }
    @IsTest
    static void calculateAccountSegmentFrmCSTestException2() {
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Active_EOR__c',0,2,'', 123, true)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Complexity__c', 0,0, 'Low', 123 , false)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Partner_Referral__c',0,0, 'Yes', 11234 ,false)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Pricing_Model__c', 0,0,'Enterprise', 34567 ,false)
        );
        CustomerSegmentationService.mockSegmentationSettings(
            getActiveSegmentationSetting('Customer_Segmentation__c.Recurring_Revenue__c',0,500,'', 12345,true)
        );
        Test.startTest();
        GP_CustomerSegmentationBatch batch = new GP_CustomerSegmentationBatch();
        Database.executeBatch(batch);
        Test.stopTest();
        Error_Handling__c ehandling = [SELECT id,Error_record__c FROM Error_Handling__c where Error_record__c!=null LIMIT 1];
        System.assertNotEquals(null, ehandling.Error_record__c);
        
    }
}