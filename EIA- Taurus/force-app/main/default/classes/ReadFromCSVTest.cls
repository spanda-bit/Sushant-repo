@isTest(IsParallel=false)
private class ReadFromCSVTest {
    
    @TestSetup
    static void setupTestData() {
        Id standardPricebookId = Test.getStandardPricebookId();
        Product2 eorService = new Product2(
            Name = 'EOR_SERVICES',
            ProductCode = 'EOR_SERVICES',
            IsActive = true
        );
        
        Product2 professional = new Product2(
            Name = 'Professional',
            ProductCode = 'PROFESSIONAL',
            IsActive = true
        );
        insert new List<Product2>{eorService,professional} ;
            
            PricebookEntry eorServiceEntry = new PricebookEntry(
                Pricebook2Id = standardPricebookId,
                Product2Id = eorService.Id,
                UnitPrice = 100.00,
                IsActive = true
            );
        
        PricebookEntry professionalEntry = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
            Product2Id = professional.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        insert new List<PricebookEntry>{eorServiceEntry,professionalEntry};
            
            Pricebook2 universalPricebook = new Pricebook2(Name = 'Universal Price Book');
        insert universalPricebook;
        
        PricebookEntry eorServiceUniversalEntry = new PricebookEntry(
            Pricebook2Id = universalPricebook.Id,
            Product2Id = eorService.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        PricebookEntry professionalUniversalEntry = new PricebookEntry(
            Pricebook2Id = universalPricebook.Id,
            Product2Id = professional.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        
        insert new List<PricebookEntry>{eorServiceUniversalEntry,professionalUniversalEntry};
            
            SBQQ__ProductOption__c professionalOption = new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c = eorService.Id,
                                                              SBQQ__Selected__c = true, SBQQ__Number__c = 100, SBQQ__OptionalSKU__c = professional.Id);
        insert professionalOption;
        //In Country creation code Region__c is added as part of EIA-5220 to avoid a CPQ Quote VR to trigger we need to ensure that the Country's Region is not null.
        Country__c ct = new Country__c(ISO_2_Code__c = 'US', GP_Legal_Entity__c = 'Globalization Partners LLC', Local_Currency__c = 'USD', Region__c = 'Americas');
        insert ct;

        //In Account creation code Account needs to be linked to Country this is modified as part of EIA-5220 to avoid a CPQ Quote VR to trigger.
        Account acc = new Account(Name = 'TestAcc', BillingCountry = 'United States', BillingCity = 'Texas', BillingState = 'Texas', CurrencyIsoCode = 'USD',BillingCountryCode = 'US',
                                      BillingStreet = '3rd cross treet', Top_Level_Industry__c = 'Biotechnology', Payment_Method__c = 'Wire', GP_Legal_Entity__c = 'Globalization Partners LLC', Country_Record__c = ct.Id);
        insert acc;
        
        Opportunity opp = new Opportunity(Name = 'TestOpp', AccountId = acc.Id, StageName = 'Discovery & Value Setting', CloseDate = System.Today(), 
                                          CurrencyIsoCode = 'USD', Payment_Method__c = 'Wire',
                                          Contracting_Currency__c = 'USD', Contracting_Country__c = 'United States', Pricebook2Id = universalPricebook.Id);
        insert opp;
        
        SBQQ__Quote__c testQuote = new SBQQ__Quote__c(
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c = opp.Id,
            CurrencyIsoCode = 'USD',
            Contracting_Currency__c = 'USD',
            Contracting_Country__c = 'United States',
            Client_Legal_Entity__c = acc.Name,
            Contracting_Region__c = 'Americas',
            Payment_Method__c = 'Wire'
        );
        insert testQuote;
                
        // Create a test ContentVersion record for the CSV file
        ContentVersion testContentVersion = new ContentVersion(
            Title = 'Test CSV File',
            PathOnClient = 'Test CSV File.csv',
            VersionData = Blob.valueOf('Country,Quantity,BasePay,VariablePay\nIndia,10,100,20\nCanada,8,80,15\nCanada,5,90,10')
        );
        insert testContentVersion;
        
        // Associate the ContentVersion record with ContentDocument
        ContentDocumentLink testContentDocLink = new ContentDocumentLink(
            ContentDocumentId = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :testContentVersion.Id].ContentDocumentId,
            LinkedEntityId = testQuote.Id,
            ShareType = 'I'
        );
        insert testContentDocLink;
    }
    
    @isTest
    static void testReadCSV() {
        // Create test data
        List<ReadFromCSV.InputVariables> inputList = new List<ReadFromCSV.InputVariables>();
        ReadFromCSV.InputVariables input = new ReadFromCSV.InputVariables();
        SBQQ__Quote__c testQuote = [SELECT Id FROM SBQQ__Quote__c];
        input.contentDocIds = new List<String>{ [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :testQuote.Id].ContentDocumentId };
        input.recordId = testQuote.Id;
        inputList.add(input);
        
        // Mock the CPQBundleCreationPOC and ScheduleQuoteSave classes
        Test.startTest();
        ReadFromCSV.readCSV(inputList);
        Test.stopTest();
        
    }
}