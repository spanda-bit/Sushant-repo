@isTest
public class TestDataFactory {
    public static List<Knowledge__kav> createArticleVersions(Integer numArticles) {
        List<Knowledge__kav> articles = new List<Knowledge__kav>();

        for (Integer i = 0; i < numArticles; i++) {
            Knowledge__kav articleV = new Knowledge__kav();
            articleV.Title = 'Article ' + i;
            articleV.Details__c = 'Details ' + i;
            articleV.Question__c = 'Question ' + i;
            articleV.Answer__c = 'Answer ' + i;
            articleV.UrlName = 'url' + i;

            articles.add(articleV);
        }

        insert articles;

        return articles;
    }

    public static User_Segment__c createUserSegmentData() {
        User_Segment__c useSegmentRec = new User_Segment__c(name = 'Test', External_Id__c = '2323223322');
        insert useSegmentRec;
        return useSegmentRec;
    }
    public static List<ArticleSyncData__c> createSyncDataForArticle(
        Knowledge__kav article,
        Integer numData,
        Enums.SyncStatus status,
        Boolean isSynced,
        Boolean isArhived,
        String sectionId
    ) {
        List<ArticleSyncData__c> dataList = new List<ArticleSyncData__c>();

        for (Integer i = 0; i < numData; i++) {
            ArticleSyncData__c data = new ArticleSyncData__c();
            data.ArticleVersionId__c = article.Id;
            data.KnowledgeArticleId__c = article.KnowledgeArticleId;
            data.Zendesk_Sync_Status__c = status.ordinal();
            data.ZendeskArticleId__c = article.Id + ' ZD';
            data.Last_sync__c = Datetime.now();
            data.Is_Synced__c = isSynced;
            data.ZendeskArchived__c = isArhived;
            data.ZendeskSectionId__c = sectionId;
            dataList.add(data);
        }

        insert dataList;

        return dataList;
    }

    public static List<ChangeEvent__c> createChangeEvent(
        Integer amount,
        Knowledge__kav article,
        Enums.ChangeEventType type
    ) {
        List<ChangeEvent__c> events = new List<ChangeEvent__c>();

        for (Integer i = 0; i < amount; i++) {
            ChangeEvent__c event = new ChangeEvent__c();
            event.ArticleVersionId__c = article.Id;
            event.Type__c = type.name();

            events.add(event);
        }

        insert events;

        return events;
    }

    public static Knowledge__DataCategorySelection createDataCategorySelectionForArticle(
        Id articleId,
        String dataCategoryGroupName,
        String DataCategoryName
    ) {
        Knowledge__DataCategorySelection selection = new Knowledge__DataCategorySelection();
        selection.ParentId = articleId;
        selection.DataCategoryGroupName = dataCategoryGroupName;
        selection.DataCategoryName = dataCategoryName;

        insert selection;

        return selection;
    }

    public static ContentVersion createContentVersion(String title) {
        ContentVersion version = new ContentVersion();
        version.Title = title;
        version.PathOnClient = 'Path';
        version.VersionData = Blob.valueOf('Test Content Data');

        insert version;

        return version;
    }

    public static ContentDocumentLink createContentDocumentLinkForArticle(Id articleId, Id ContentDocumentId) {
        ContentDocumentLink link = new ContentDocumentLink();
        link.ContentDocumentId = ContentDocumentId;
        link.LinkedEntityId = articleId;

        insert link;

        return link;
    }

    public static SectionMapping__c createSectionMapping(String sectionName, String ZendeskSectionId) {
        SectionMapping__c mapping = new SectionMapping__c();
        mapping.SectionName__c = sectionName;
        mapping.ZendeskSectionId__c = ZendeskSectionId;

        insert mapping;

        return mapping;
    }

    public static List<TopicAssignment> createTopicForArticle(Id articleId, Integer amount) {
        List<TopicAssignment> topics = new List<TopicAssignment>();
        for (Integer i = 0; i < amount; i++) {
            Topic topic = new Topic();
            topic.Name = 'Unit Test Topic ' + i;

            insert topic;

            TopicAssignment topica = new TopicAssignment();
            topica.EntityId = articleId;
            topica.TopicId = topic.Id;
            topics.add(topica);
        }

        insert topics;

        return topics;
    }

    public static void deleteContentDocumentLink(Id contentDocumentLinkId) {
        ContentDocumentLink contentDocumentLink = [
            SELECT Id
            FROM ContentDocumentLink
            WHERE Id = :contentDocumentLinkId
        ];

        delete contentDocumentLink;
    }

    public static void deleteTopicAssignment(Id topicAssignmentId) {
        TopicAssignment topicAssignment = [
            SELECT Id
            FROM TopicAssignment
            WHERE Id = :topicAssignmentId
        ];

        delete topicAssignment;
    }

    public static IntercomSectionMapping__c createIntercomSectionMapping(String sectionName, String IntercomSectionId) {
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c();
        mapping.SectionName__c = sectionName;
        mapping.IntercomSectionId__c = IntercomSectionId;

        insert mapping;

        return mapping;
    }

    public static List<SalesForceService.Categorization> createCategorizations(
        Integer amount,
        String categoryLabel,
        String sectionName,
        String sectionLabel
    ) {
        List<SalesForceService.Categorization> categorizations = new List<SalesForceService.Categorization>{};

        for (Integer i = 0; i < amount; i++) {
            SalesForceService.Categorization categorization = new SalesForceService.Categorization();
            categorization.categoryLabel = categoryLabel;
            categorization.sectionName = sectionName + (i + 1);
            categorization.sectionLabel = sectionLabel + (i + 1);
            categorizations.add(categorization);
        }
        return categorizations;
    }

    public static List<IntercomArticleSyncData__c> createIntercomArticleSyncData(
        Knowledge__kav article,
        Integer numData,
        Enums.SyncStatus status,
        Boolean isSynced,
        Boolean isArchived,
        String sectionId
    ) {
        List<IntercomArticleSyncData__c> dataList = new List<IntercomArticleSyncData__c>();

        for (Integer i = 0; i < numData; i++) {
            IntercomArticleSyncData__c data = new IntercomArticleSyncData__c();
            data.ArticleVersionId__c = article.Id;
            data.KnowledgeArticleId__c = article.KnowledgeArticleId;
            data.IntercomSyncStatus__c = status.ordinal();
            data.IntercomArticleId__c = article.Id + ' Intercom';
            data.LastSync__c = Datetime.now();
            data.IsSynced__c = isSynced;
            data.IntercomArchived__c = isArchived;
            data.IntercomSectionId__c = sectionId;
            dataList.add(data);
        }

        insert dataList;

        return dataList;
    }
    private static List<DataCategory> getAllCategories(List<DataCategory> categories) {
        if (categories.isEmpty()) {
            return new List<DataCategory>();
        } else {
            List<DataCategory> categoriesClone = categories.clone();
            DataCategory category = categoriesClone[0];
            List<DataCategory> allCategories = new List<DataCategory>{ category };
            categoriesClone.remove(0);
            categoriesClone.addAll(category.getChildCategories());
            allCategories.addAll(getAllCategories(categoriesClone));
            return allCategories;
        }
    }
    public static Map<String, List<DataCategory>> getDataCategories(String objectType) {
        Map<String, List<DataCategory>> parentDataCategoryChildDataCategoriesMap = new Map<String, List<DataCategory>>();
        List<DescribeDataCategoryGroupResult> describeCategoryResult;
        List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResult;
        List<String> objTypes = new List<String>();
        objTypes.add(objectType); //'KnowledgeArticleVersion'
        List<DataCategoryGroupSobjectTypePair> typePairs = new List<DataCategoryGroupSobjectTypePair>();
        describeCategoryResult = Schema.describeDataCategoryGroups(objTypes);

        for (DescribeDataCategoryGroupResult groupResult : describeCategoryResult) {
            DataCategoryGroupSobjectTypePair typePair = new DataCategoryGroupSobjectTypePair();
            typePair.setSobject(groupResult.getSobject());
            typePair.setDataCategoryGroupName(groupResult.getName());
            typePairs.add(typePair);
        }

        describeCategoryStructureResult = Schema.describeDataCategoryGroupStructures(typePairs, false);

        for (DescribeDataCategoryGroupStructureResult structRes : describeCategoryStructureResult) {
            DataCategory[] toplevelCategories = structRes.getTopCategories();
            List<DataCategory> allCategories = getAllCategories(toplevelCategories);

            for (DataCategory firstLevelDataCategory : allCategories) {
                DataCategory[] secondLevelCategories = firstLevelDataCategory.getChildCategories();
                String parentCategoryname = firstLevelDataCategory.getName();
                if (parentDataCategoryChildDataCategoriesMap.containsKey(parentCategoryname)) {
                    parentDataCategoryChildDataCategoriesMap.get(parentCategoryname).addAll(secondLevelCategories);
                } else {
                    parentDataCategoryChildDataCategoriesMap.put(parentCategoryname, secondLevelCategories);
                }
            }
        }
        return parentDataCategoryChildDataCategoriesMap;
    }

    public static Account createAccount(String currencyIsoCode, String pricingModel, Boolean isInsert) {
        return createAccount(
            'Test Account ' + GpCrmI_FakeDataGenerator.getRandomString(8),
            currencyIsoCode,
            pricingModel,
            isInsert
        );
    }

    // Return Account Record
    public static Account createAccount(String name, String currencyIsoCode, String pricingModel, Boolean isInsert) {
        Country__c countryRecord = createCountryIfMissing(true);
        //In below line Country_Record__c = countryRecord.Id is added as part of EIA-5220 to avoid a CPQ Quote VR to trigger we need to ensure that the Account is linked to an Country.
        Account acc = new Account(
            Name = name,
            Client_Legal_Entity_Name__c = name,
            CurrencyIsoCode = currencyIsoCode,
            BillingCity = 'New York',
            BillingCountry = 'United States',
            BillingState = 'New York',
            BillingStreet = '66 John St 2nd floor',
            BillingPostalCode = '10038',
            Phone = Integer.valueOf((Math.random() * 1000)) +
                '' +
                Integer.valueOf((Math.random() * 1000)) +
                ' ' +
                Integer.valueOf((Math.random() * 1000)),
            Account_Type_Defined__c = 'Public',
            Website = 'https://www.google.com',
            Top_Level_Industry__c = 'Other',
            Proffesional_Account_Manager__c = UserInfo.getUserId(),
            OwnerId = UserInfo.getUserId(),
            Pricing_Model__c = pricingModel,
            //DNBoptimizer__DNB_D_U_N_S_Number__c  = 'CLeCVCXt', DNBI__DnB_DUNS_NO__c = 'whjNuOZc', Is_GP_Recruit_Customer__c = false,
            DNBI__DnB_Status__c = 'Completed',
            DNBI__DnB_Application_ID__c = 'test' + Math.random(),
            Industry = 'Transportation',
            GP_Legal_Entity__c = 'Globalization Partners LLC',
            Payment_Method__c = 'Wire',
            Country_Record__c = countryRecord.Id,
            Refundable_deposit_in_months__c = 6.0,
            GPP_Client_Id__c = '1234',
            GPP_Last_Sent_Date__c = DateTime.now(),
            Customer_Adoption_Manager__c = UserInfo.getUserId()
        );
        if (isInsert) {
            insert acc;
            return acc;
        }
        return acc;
    }

    public static Account createPartnerAccount(String name) {
        Account acc = createAccount(name, 'USD', 'Meridian Core', true);
        acc.Type = 'Partner';
        update acc;
        return acc;
    }
    //Return Pricebook2 Record
    public static Pricebook2 createPriceBook(String pricebookName, Boolean isInsert) {
        return createPriceBook(pricebookName, true, isInsert);
    }

    public static Pricebook2 createPriceBook(String pricebookName, Boolean isDefault, Boolean isInsert) {
        Pricebook2 pricebook = new Pricebook2(Name = pricebookName, isActive = true, Default_Price_Book__c = isDefault);
        if (isInsert) {
            insert pricebook;
            return pricebook;
        }
        return pricebook;
    }

    //Return Product2 Record
    public static Product2 createProduct(String currencyIsoCode, Boolean isInsert) {
        return createProduct('G-P Contractor', 'GP_CONTRACTOR', currencyIsoCode, isInsert);
    }

    public static Product2 createProduct(String name, String productCode, String currencyIsoCode, Boolean isInsert) {
        Product2 product = new Product2(
            Name = name,
            productCode = productCode,
            isActive = true,
            CurrencyIsoCode = currencyIsoCode,
            Contractor__c = 3,
            Country_Product_ISO__c = 'US',
            Description = 'G-P Contractor',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__SubscriptionType__c = 'Renewable'
        );

        if (isInsert) {
            insert product;
            return product;
        }
        return product;
    }

    public static SBQQ__ProductOption__c createProductOption(Id configuredSku, Id optionalSku, Boolean isInsert) {
        SBQQ__ProductOption__c option = new SBQQ__ProductOption__c(
            SBQQ__ConfiguredSKU__c = configuredSku,
            SBQQ__OptionalSKU__c = optionalSku,
            SBQQ__Number__c = 1
        );
        if (isInsert) {
            insert option;
            return option;
        }
        return option;
    }

    //Return PricebookEntry Standard Record
    public static PricebookEntry createPricebookEntryStandard(Id product2Id, Boolean isInsert) {
        PricebookEntry entryStandard = new PricebookEntry(
            pricebook2Id = Test.getStandardPricebookId(),
            product2id = product2Id,
            unitprice = 1249.0,
            isactive = true
        );
        if (isInsert) {
            insert entryStandard;
            return entryStandard;
        }
        return entryStandard;
    }

    //Return PricebookEntry Record
    public static PricebookEntry createPricebookEntry(Id pricebookId, Id product2Id, Boolean isInsert) {
        PricebookEntry entry = new PricebookEntry(
            pricebook2Id = pricebookId,
            product2id = product2Id,
            unitprice = 0,
            isactive = true,
            Minimum_Monthly_Service_Fee__c = Decimal.valueOf('49'),
            Monthly_Fee_Standard__c = Decimal.valueOf('49'),
            Monthly_Service_Fee__c = Decimal.valueOf('49')
        );
        if (isInsert) {
            insert entry;
            return entry;
        }
        return entry;
    }

    public static SBQQ__ContractedPrice__c createRandomContractedPrice(Id accountId) {
        return createRandomContractedPrice(accountId, Date.today(), true);
    }

    // Return Contracted Price Record
    public static SBQQ__ContractedPrice__c createRandomContractedPrice(
        Id accountId,
        Date effectiveDate,
        Boolean IsInsert
    ) {
        Product2 product = new Product2();
        product.Name = 'ONE-TIME SETUP FEE';
        product.ProductCode = 'ONE-TIME SETUP FEE';
        product.isActive = true;
        product.CurrencyIsoCode = 'USD';
        product.Country_Product_ISO__c = 'US';
        insert product;

        SBQQ__ContractedPrice__c record = new SBQQ__ContractedPrice__c();
        record.SBQQ__Account__c = accountId;
        record.SBQQ__EffectiveDate__c = effectiveDate;
        record.SBQQ__Price__c = 100;
        record.SBQQ__FilterField__c = 'Country_plus_Product__c ';
        record.SBQQ__Operator__c = 'equals';
        record.SBQQ__FilterValue__c = '-MERIDIAN_CORE';
        record.Product_custom__c = product.Id;

        if (isInsert) {
            insert record;
            return record;
        }
        return record;
    }

    //Return Contact Record
    public static Contact createContact(Id acctId, Boolean isInsert) {
        Contact contact = new Contact(
            LastName = GpCrmI_FakeDataGenerator.getRandomString(8),
            FirstName = GpCrmI_FakeDataGenerator.getRandomString(8),
            Email = GpCrmI_FakeDataGenerator.getRandomEmail(),
            AccountId = acctId,
            Title = 'Tester',
            MailingCountry = 'United States',
            MailingState = 'New York',
            Phone = '1290456739',
            Mobile_Phone__c = '7585367891'
        );
        if (isInsert) {
            insert contact;
            return contact;
        }
        return contact;
    }

    public static Opportunity createOpportunity(Id accId, Boolean isInsert) {
        return createOpportunity('Test Oppty ' + GpCrmI_FakeDataGenerator.getRandomString(8), accId, isInsert); //Changed by Harpreet Singh - passing isInsert instead of hardcoded true
    }

    public static Opportunity createOpportunity(String oppName, Id accId, Boolean isInsert) {
        Pricebook2 priceBook = TestDataFactory.createPriceBook('USD Price Book', true);
        Contact contact = TestDataFactory.createContact(accId, true);
        String mainRecordTypeId =
            '' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
        return createOpportunity(oppName, mainRecordTypeId, accId, priceBook.Id, contact, isInsert);
    }

    public static Opportunity createOpportunity(
        Id recordTypeId,
        Id accId,
        Id priceBookId,
        Contact contact,
        Boolean isInsert
    ) {
        return createOpportunity(
            'Test Oppty ' + GpCrmI_FakeDataGenerator.getRandomString(8),
            recordTypeId,
            accId,
            priceBookId,
            contact,
            isInsert
        );
    }

    //Return Opportunity Record
    public static Opportunity createOpportunity(
        String oppName,
        Id recordTypeId,
        Id accId,
        Id priceBookId,
        Contact contact,
        Boolean isInsert
    ) {
        Opportunity opp = new Opportunity(
            Name = oppName,
            AccountId = accId,
            RecordTypeId = recordTypeId,
            StageName = 'Discovery & Value Setting',
            DNBI__DnB_Application_ID__c = 'abc',
            DNBI__DnB_Status__c = 'Completed',
            CloseDate = Date.today(),
            SAL_by_Sales__c = 'yes',
            Required_Detail_on_Win_Loss__c = 'test',
            Type = 'New Business',
            Existing_Business_Deal_Classification__c = '',
            Customer_Advocate_Source__c = 'Discount Provided',
            ADP_Lead_Source__c = 'ADP Canada',
            Pricebook2Id = priceBookId,
            NCA_Is_customer_ready_to_send_an_offer__c = 'yes',
            Competitors_Involved__c = 'yes',
            NCA_Has_new_hire_candidate_been_selected__c = 'yes',
            NCA_Is_new_hire_a_current_contractor__c = 'no',
            NCA_Is_new_hire_working_with_customer__c = 'yes',
            NCANeed_to_onboard_for_less_than_10_day__c = 'yes',
            NCA_Strategic_account__c = 'yes',
            Need_Background__c = 'no',
            Immediate_Headcount__c = '1',
            M_A__c = '1',
            Any_specific_terms__c = '1',
            Headcount__c = '1',
            Expected_Onboarding_Date__c = Date.today(),
            Are_we_recognizing_seniority__c = '1',
            Any_specific_discounts__c = '1',
            Provide_Supplemental_benefits__c = '1',
            CurrencyIsoCode = 'USD',
            Contracting_Country__c = 'United States',
            Contracting_Currency__c = 'USD',
            OwnerId = UserInfo.getUserId(),
            Customer_Company_Admin__c = contact.Id,
            Location_Customer_Company_Admin__c = contact.MailingCountry,
            LeadSource = 'ABM',
            NextStep = 'test oppty',
            Engagement_Type__c = 'Inbound',
            Post_Sale_Survey_Response_Received__c = true,
            Metrics__c = 'Increase revenue in 50% in 2 years',
            Economic_Buyer__c = 'Jonathan E.',
            Decision_Criteria__c = 'Meeting with CEO',
            Decision_Process__c = 'Analyze Proposal > See Benefits',
            Paper_Process__c = 'Proposal, MA',
            Identified_Pain__c = 'Cannot hire professionals in Brazil',
            Champion__c = 'Timothy K.',
            Competition__c = 'X Company'
        );
        if (isInsert) {
            insert opp;
            return opp;
        }
        return opp;
    }

    public static Lead createLead(String email, Boolean isInsert) {
        Lead lead = new Lead(
            Email = email,
            FirstName = 'Test',
            LastName = 'User',
            Company = 'Test Company',
            LeadSource = 'Instagram',
            Country = 'United States'
        );
        if (isInsert) {
            insert lead;
            return lead;
        }
        return lead;
    }

    // Return User Data
    private static User getTestUser() {
        List<User> users = [SELECT Id FROM User WHERE UserName = 'admin_test_gp_8230@test.com' LIMIT 1];
        if (users.size() == 1)
            return users.get(0);
        else
            return createRandomUser(true);
    }

    public static User createUserByProfile(String profileName, Boolean isInsert) {
        Profile profile = [SELECT Id FROM Profile WHERE Name = :profileName];
        User user = new User(
            Email = 'random@random.com',
            UserName = 'admin_test_gp_8230@test.com',
            LastName = 'admin',
            Alias = 'admin',
            ProfileId = profile.Id,
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            Country = 'United States',
            FederationIdentifier = UUID.randomUUID().toString()+'@random.invalid.com',
            EmployeeNumber ='001052'
        );

        if (isInsert) {
            System.runAs(new User(Id = UserInfo.getUserId())) {
                insert user;
                return user;
            }

        }
        return user;
    }
    //Return User Record
    public static User createRandomUser(Boolean isInsert) {
        return createUserByProfile('ITAdmin', isInsert);
    }

    //Return SBQQ__QuoteProcess__c Record
    public static SBQQ__QuoteProcess__c createRandomQuoteProcess(Boolean isInsert) {
        SBQQ__QuoteProcess__c process = new SBQQ__QuoteProcess__c(Name = 'Default Quote Process');
        if (isInsert) {
            insert process;
            return process;
        }
        return process;
    }

    public static Id getDefaultQuoteProcessId() {
        List<SBQQ__QuoteProcess__c> records = [SELECT Id, Name FROM SBQQ__QuoteProcess__c ORDER BY CreatedDate LIMIT 1];
        if (records.size() == 0) {
            SBQQ__QuoteProcess__c process = createRandomQuoteProcess(true);
            return process.Id;
        }
        return records.get(0).Id;
    }

    //Return SBQQ__Quote__c Record
    public static SBQQ__Quote__c createRandomQuote(
        Id opptyId,
        String currencyIsoCode,
        String paymentMethod,
        String pricingModel,
        Boolean isInsert
    ) {
        User user = getTestUser();

        Opportunity opp = [
            SELECT
                Contracting_Country__c,
                Account.Client_Legal_Entity_Name__c,
                Type,
                AccountId,
                Account.GP_Legal_Entity__c,
                Account.Contracting_Country__c
            FROM Opportunity
            WHERE Id = :opptyId
        ];
        //In below line SBQQ__Account__c = opp.AccountId is added as part of EIA-5220 to avoid a CPQ Quote VR to trigger we need to ensure that the Quote is linked to an Account.
        SBQQ__Quote__c quote = new SBQQ__Quote__c(
            SBQQ__Opportunity2__c = opptyId,
            SBQQ__Primary__c = true,
            SBQQ__StartDate__c = Date.today().addDays(6),
            CurrencyIsoCode = currencyIsoCode,
            Pricing_Model__c = pricingModel,
            Contracting_Country__c = opp.Contracting_Country__c,
            SBQQ__Account__c = opp.AccountId,
            Contracting_Currency__c = currencyIsoCode,
            Refundable_deposit_in_months__c = 3,
            SBQQ__SubscriptionTerm__c = 12,
            Invoices_withdrawal_type__c = 'Wire',
            Contracting_Region__c = 'Americas',
            Payment_Terms__c = '3',
            Payment_Method__c = paymentMethod,
            MA_Effective_Date__c = Date.today(),
            Client_Legal_Entity__c = opp.Account.Client_Legal_Entity_Name__c
        );
        Boolean isMeridian = pricingModel.toLowerCase().startsWith('meridian');
        Boolean isContractorOnly = pricingModel.toLowerCase().startsWith('contractor only');
        Boolean isExistingBusiness = opp.Type == 'Existing Business';

        if (!isExistingBusiness) {
            String hex = EncodingUtil.convertToHex(Crypto.generateAesKey(128)).substring(0, 12);
            quote.Docu_Envelope_ID__c = '7e5bd754-357b-4f7b-b368-' + hex;
        }
        quote.Months_Until_Grace_Period_Ends__c = '';
        if (isMeridian) {
            if (isExistingBusiness) {
                quote.Sub_Type__c = 'Meridian Renegotiation';
            } else {
                quote.Sub_Type__c = 'Meridian Quote';
            }
        } else {
            if (isExistingBusiness) {
                quote.Sub_Type__c = 'Enterprise Expansion';
            } else {
                quote.Sub_Type__c = 'Legacy';
            }

            if (isContractorOnly) {
                quote.Sub_Type__c = 'Meridian Quote';
            }

            // this fields makes the CPQ 1 products appear when clicking on "Edit products"
            quote.SBQQ__QuoteProcessId__c = getDefaultQuoteProcessId();
        }

        if (isInsert) {
            try {
                insert quote;
                return quote;
            } catch (Exception e) {
                throw new GpCrmI_Exception(
                    'error creating the quote with payment method ' +
                        quote.Payment_Method__c +
                        ' currency: ' +
                        quote.Contracting_Currency__c +
                        ' account GP legal entity: ' +
                        opp.Account.GP_Legal_Entity__c +
                        ' account client legal entity: ' +
                        opp.Account.Client_Legal_Entity_Name__c +
                        ' account contracting country: ' +
                        opp.Account.Contracting_Country__c +
                        ' error message: ' +
                        e.getMessage()
                );
            }
        }
        return quote;
    }

    // Return SBQQ__QuoteLine__c Record
    public static SBQQ__QuoteLine__c createRandomQuoteLine(
        Id oppId,
        Id priceBookEntryId,
        Boolean isContractor,
        Boolean isInsert
    ) {
        Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c, Pricebook2Id FROM Opportunity WHERE Id = :oppId];
        PriceBookEntry pricebookEntry = [SELECT Id, product2Id FROM PriceBookEntry WHERE Id = :priceBookEntryId];

        SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = opp.SBQQ__PrimaryQuote__c,
            SBQQ__Product__c = pricebookEntry.product2Id,
            SBQQ__PricebookEntryId__c = pricebookEntry.Id,
            SBQQ__StartDate__c = Date.today().addDays(7),
            Country_Product__c = !isContractor,
            Setup_Fee_Professional__c = 432,
            SBQQ__Number__c = 1,
            SBQQ__CustomerPrice__c = 767,
            SBQQ__Quantity__c = 4,
            SBQQ__ComponentListTotal__c = 173,
            SBQQ__ProratedListPrice__c = 478,
            SBQQ__SubscriptionPricing__c = 'Fixed Price',
            Price_Info_Populated__c = true,
            SBQQ__Bundled__c = false,
            SBQQ__Bundle__c = true,
            Primary_Product__c = true,
            SBQQ__PriceEditable__c = true,
            SBQQ__Optional__c = false,
            Min_Monthly_Service_Fee_Original__c = 1501,
            Monthly_Fee_Variable__c = 0,
            Setup_Fee_per_Additional_Professional__c = 2007,
            Monthly_Service_Fee_Original__c = 16,
            Ann_Tax_Filling_Fee_Net_Price_Child__c = 17,
            X1_time_3rd_party_Fees_for_Pension_Plan__c = 'One-time third-party fees for pension plan setup, if required, per Professional: USD 200',
            Total_Monthly_Cost__c = 0,
            Estimated_Social_Charges__c = 1,
            Accruing_statutory_severance__c = 1,
            VAT_GST__c = 1,
            Monthly_Currency_Fee__c = 1,
            Monthly_Service_Fee__c = 1,
            SBQQ__ListPrice__c = 1,
            SBQQ__NetPrice__c = 1,
            Markup_on_Expenses__c = 1,
            Markup_on_Expenses_amount__c = 1,
            Original_Monthly_Total_Fee__c = 20,
            Base__c = 10,
            Variable__c = 4,
            Monthly_Fee_Total__c = 10,
            Global_Remote_Work__c = 10,
            Estimated_Social_Charges_Override__c = 12
        );

        if (isInsert) {
            insert line;
            return line;
        }
        return line;
    }

    public static Country__c createCountryIfMissing(Boolean isInsert) {
        List<Country__c> records = [
            SELECT Id, Name, Active__c, Local_Currency__c, Region__c, ISO_2_Code__c, GP_Legal_Entity__c
            FROM Country__c
            WHERE Name = 'United States'
            LIMIT 1
        ];
        if (records.size() > 0) {
            //The below update code is added as part of EIA-5220 to avoid a CPQ Quote VR to trigger we need to ensure that the Country Region is not null.
            Country__c countryRecord = records.get(0);
            if (countryRecord.Region__c == null) {
                countryRecord.Region__c = 'Americas';
                update countryRecord;
            }
            return countryRecord;
        } else
            return createCountry(isInsert);
    }

    //Return Country__c Record
    public static Country__c createCountry(Boolean isInsert) {
        Country__c countryRec = new Country__c(
            Name = 'United States',
            GPP_Friendly_Name__c = 'United States',
            Active__c = true,
            Local_Currency__c = 'USD',
            Region__c = 'Americas',
            ISO_2_Code__c = 'US',
            GP_Legal_Entity__c = 'Globalization Partners LLC'
        );
        if (isInsert) {
            insert countryRec;
            createProvince(countryRec.Id);
            return countryRec;
        }
        return countryRec;
    }

    public static Province__c createProvince(Id countryId) {
        // TODO for now the province is tied to United States. This has to be more dynamic in the future
        Province__c province = new Province__c(
            Country__c = countryId,
            Name = 'New York',
            GPP_Friendly_Name__c = 'New York'
        );
        insert province;
        return province;
    }

    //Return DiscountSchedule Record
    public static SBQQ__DiscountSchedule__c createDiscountSchedule(String discountScheduleName, Boolean isInsert) {
        SBQQ__DiscountSchedule__c discountSchedule = new SBQQ__DiscountSchedule__c(Name = discountScheduleName);

        if (isInsert) {
            insert discountSchedule;
            return discountSchedule;
        }
        return discountSchedule;
    }

    /**
     * @param currencyIsoCode ex: USD
     *
     * @return the Country__c created
     */
    public static Country__c createCountryByCurrencyIsoCode(String countryName, String currencyIsoCode) {
        String countryCode = getIsoCodeByCountryName(countryName);
        List<Country__c> records = [
            SELECT Id, Name, Active__c, Local_Currency__c, ISO_2_Code__c, GP_Legal_Entity__c
            FROM Country__c
            WHERE ISO_2_Code__c = :countryCode
        ];
        if (records.size() > 0) {
            return records.get(0);
        } else {
            Country__c country = new Country__c(
                Name = countryName,
                GPP_Friendly_Name__c = countryName,
                Active__c = true,
                Local_Currency__c = currencyIsoCode,
                ISO_2_Code__c = countryCode,
                GP_Legal_Entity__c = 'Globalization Partners LLC'
            );
            insert country;
            return country;
        }
    }

    public static Advisory_Services__c createAdvisoryService(
        String name,
        String currencyIsoCode,
        Date startDate,
        String advisoryPricingModel,
        Boolean insertFlag
    ) {
        Advisory_Services__c advisoryServiceRecord = new Advisory_Services__c();
        advisoryServiceRecord.Name = name;
        advisoryServiceRecord.CurrencyISOCode = currencyIsoCode;
        advisoryServiceRecord.Status__c = 'Not Started';
        advisoryServiceRecord.Contract_Start_Date__c = startDate;
        advisoryServiceRecord.Advisory_Pricing_Model__c = advisoryPricingModel;
        if (insertFlag) {
            insert advisoryServiceRecord;
            return advisoryServiceRecord;
        }

        return advisoryServiceRecord;
    }

    public static Case createAdvisoryServiceCase(Id advisoryServiceId, Id assignedToId, Boolean insertFlag) {
        Case advisoryCase = new Case();
        advisoryCase.Advisory_Service__c = advisoryServiceId;
        advisoryCase.Advisory_Assigned_To__c = assignedToId;
        advisoryCase.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
            .get('Advisory_Case')
            .getRecordTypeId();
        if (insertFlag) {
            insert advisoryCase;
            return advisoryCase;
        }
        return advisoryCase;
    }

    public static Advisory_Billing__c createAdvisoryBilling(
        Id caseId,
        Decimal hoursWorked,
        String minsWorked,
        Date billableDate,
        String workDoneBy,
        Boolean insertFlag
    ) {
        Advisory_Billing__c advisoryBillingRecord = new Advisory_Billing__c();

        advisoryBillingRecord.Case__c = caseId;
        advisoryBillingRecord.Hours_worked__c = hoursWorked;
        advisoryBillingRecord.Minutes_Worked__c = minsWorked;
        advisoryBillingRecord.Billable_Date__c = billableDate;
        advisoryBillingRecord.Work_Done_By__c = workDoneBy;

        if (insertFlag) {
            insert advisoryBillingRecord;
            return advisoryBillingRecord;
        }
        return advisoryBillingRecord;
    }

    public static String getIsoCodeByCountryName(String countryName) {
        if (countryName == null)
            return null;
        Schema.DescribeFieldResult fieldResult = User.Countrycode.getDescribe();
        List<Schema.PicklistEntry> pickListValues = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry pickListEntry : pickListValues) {
            // pickListEntry.getLabel() returns the country name
            // pickListEntry.getValue() returns the country code
            if (pickListEntry.getLabel().toLowerCase() == countryName.toLowerCase()) {
                return pickListEntry.getValue();
            }
        }
        return null;
    }

    public static Opportunity createOpportunity() {
        String name = 'Test oppty ' + GpCrmI_FakeDataGenerator.getRandomString(8);
        // a very basic oppty when only needed is an id
        RecordType selfServeRecordType = [
            SELECT Id
            FROM RecordType
            WHERE SobjectType = 'Opportunity' AND Name = 'Self Serve'
        ];
        Opportunity oppty = new Opportunity();
        oppty.Name = name;
        oppty.CloseDate = Date.today();
        oppty.RecordTypeId = selfServeRecordType.Id;
        oppty.StageName = 'Discovery & Value Setting';
        insert oppty;
        return oppty;
    }

    public static Country_Specific_Fee__c createRandomCountryFee(Country__c country) {
        Product2 product = new Product2();
        product.ProductCode = 'EEB_LOCAL';
        product.Name = 'Product';
        insert product;

        Country_Specific_Fee__c fee = new Country_Specific_Fee__c();
        fee.Name = 'Fee';
        fee.Product__c = product.Id;
        fee.Mark_up__c = 4;
        fee.Percentage_Price__c = 10;
        fee.Country__c = country.Id;
        fee.Effective_Date__c = Date.today();
        fee.Reason_for_creation_change__c = 'any reason';
        fee.Fee_Type__c = 'Percentage';
        fee.Activate_this_record__c = true;
        // fee.Product_Code__c = 'ABC'; // this is not writeable

        insert fee;
        return fee;
    }

    public static Country_Price__c createRandomCountryPrice(Country_Specific_Fee__c fee) {
        Country_Price__c price = new Country_Price__c();
        price.Country_Specific_Fee__c = fee.Id;
        price.List_Price__c = 2500;
        insert price;
        return price;
    }

    public static Country_Specific_Fee__c createRandomCountryFeeWithoutInserting(string countryId) {
        Product2 product = new Product2();
        product.ProductCode = 'EEB_LOCAL';
        product.Name = 'Product ' + GpCrmI_FakeDataGenerator.getRandomString(3);
        insert product;

        Country_Specific_Fee__c fee = new Country_Specific_Fee__c();
        fee.Name = 'Fee' + GpCrmI_FakeDataGenerator.getRandomString(3);
        fee.Product__c = product.Id;
        fee.Mark_up__c = 4;
        fee.Percentage_Price__c = 10;
        fee.Country__c = countryId;
        fee.Effective_Date__c = Date.today();
        fee.Reason_for_creation_change__c = 'any reason';
        fee.Fee_Type__c = 'Percentage';
        fee.Activate_this_record__c = true;

        return fee;
    }

    public static List<Product2> getProductByName(String name) {
        return [SELECT Id FROM Product2 WHERE Name = :name];
    }

    public static Product2 createManagementFeeProduct() {
        return createManagementFeeProduct(false);
    }

    public static Product2 createManagementFeeProduct(Boolean returnExisting) {
        if (returnExisting) {
            List<Product2> records = getProductByName('Meridian Prime G-P Management Fee');
            if (records != null && records.size() > 0)
                return records.get(0);
        }
        Product2 product = new Product2();
        product.Name = 'Meridian Prime G-P Management Fee';
        product.ProductCode = 'MERIDIAN_PRIME';
        product.isActive = true;
        product.CurrencyIsoCode = 'USD';
        product.Country_Product_ISO__c = 'US';
        insert product;
        return product;
    }

    public static SBQQ__ContractedPrice__c createRandomContractedPriceWithTiers(Id accountId) {
        Product2 product = createManagementFeeProduct();
        SBQQ__DiscountSchedule__c discount = createRandomDiscountSchedule(product);
        SBQQ__DiscountTier__c tier1 = createRandomTier(discount);
        return createRandomContractedPriceWithMeridianPrime(accountId, product, discount);
    }

    public static SBQQ__ContractedPrice__c createRandomContractedPriceWithMeridianPrime(
        Id accountId,
        Product2 product,
        SBQQ__DiscountSchedule__c discount
    ) {
        SBQQ__ContractedPrice__c record = new SBQQ__ContractedPrice__c();
        record.SBQQ__Account__c = accountId;
        record.SBQQ__EffectiveDate__c = Date.today();
        record.CurrencyIsoCode = 'USD';
        record.SBQQ__FilterField__c = 'Country_plus_Product__c ';
        record.SBQQ__Operator__c = 'equals';
        record.SBQQ__FilterValue__c = '-MERIDIAN_PRIME';
        record.Product_custom__c = product.Id;
        record.SBQQ__DiscountSchedule__c = discount.Id;

        insert record;
        return record;
    }

    public static SBQQ__DiscountSchedule__c createRandomDiscountSchedule(Product2 product) {
        SBQQ__DiscountSchedule__c discount = new SBQQ__DiscountSchedule__c();
        discount.SBQQ__Product__c = product.Id;
        discount.USD_List_Price__c = 155;
        insert discount;
        return discount;
    }

    public static SBQQ__DiscountTier__c createRandomTier(SBQQ__DiscountSchedule__c discount) {
        SBQQ__DiscountTier__c tier1 = new SBQQ__DiscountTier__c();
        tier1.SBQQ__Schedule__c = discount.Id;
        tier1.SBQQ__Discount__c = 10;
        tier1.SBQQ__Price__c = 100;
        tier1.SBQQ__Number__c = 1;
        tier1.CurrencyIsoCode = 'USD';
        tier1.SBQQ__LowerBound__c = 1;
        tier1.SBQQ__UpperBound__c = 3;
        tier1.SBQQ__DiscountAmount__c = 20;
        insert tier1;
        return tier1;
    }

    public static SBQQ__Quote__c createRandomQuoteMeridianCore(Id opportunityId, Boolean returnExisting) {
        return createRandomQuote(opportunityId, 'USD', 'Wire', 'Meridian Core', returnExisting);
    }
    public static SBQQ__Quote__c createRandomQuoteMeridianCore(Id opportunityId) {
        return createRandomQuote(opportunityId, 'USD', 'Wire', 'Meridian Core', false);
    }

    public static SBQQ__QuoteLine__c createRandomQuoteLineContractor(Id oppId) {
        //Id oppId,Id priceBookEntryId,Boolean isContractor,Boolean isInsert
        PricebookEntry pricebookEntry = createPricebookEntryContractor();
        return createRandomQuoteLine(oppId, pricebookEntry.Id, true, true);
    }

    public static PricebookEntry createPricebookEntryContractor() {
        Product2 product1 = new Product2();
        product1.Name = 'G-P Contractor';
        product1.productCode = 'G-P Contractor';
        product1.isActive = true;
        //product1.Country_Product__c = false;
        product1.CurrencyIsoCode = 'USD';
        product1.Country_Product_ISO__c = 'US';

        insert product1;

        // it is required to add the products also to the standard pricebook
        PricebookEntry entryStandard = new PricebookEntry();
        entryStandard.pricebook2Id = Test.getStandardPricebookId();
        entryStandard.product2id = product1.id;
        entryStandard.unitprice = 412.0;
        entryStandard.isActive = true;
        insert entryStandard;

        List<PricebookEntry> entries = [
            SELECT Id, pricebook2Id, product2id, unitprice, isActive
            FROM PricebookEntry
            WHERE product2id = :product1.id
            LIMIT 1
        ];
        if (entries.size() == 1) {
            return entries.get(0);
        } else {
            PricebookEntry entry1 = new PricebookEntry();
            entry1.pricebook2Id = entryStandard.pricebook2Id;
            entry1.product2id = product1.id;
            entry1.unitprice = 412.0;
            entry1.isActive = true;
            insert entry1;
            return entry1;
        }
    }

    public static PricebookEntry createPricebookEntry() {
        Product2 product1 = new Product2();
        product1.Name = 'Uruguay';
        product1.productCode = 'Uruguay';
        product1.isActive = true;
        //product1.Country_Product__c = true;
        product1.CurrencyIsoCode = 'USD';
        product1.Country_Product_ISO__c = 'US';

        insert product1;

        // it is required to add the products also to the standard pricebook
        PricebookEntry entryStandard = new PricebookEntry();
        entryStandard.pricebook2Id = Test.getStandardPricebookId();
        entryStandard.product2id = product1.id;
        entryStandard.unitprice = 1249.0;
        entryStandard.isActive = true;
        insert entryStandard;

        List<PricebookEntry> entries = [
            SELECT Id, pricebook2Id, product2id, unitprice, isActive
            FROM PricebookEntry
            WHERE product2id = :product1.id
            LIMIT 1
        ];
        if (entries.size() == 1) {
            return entries.get(0);
        } else {
            PricebookEntry entry1 = new PricebookEntry();
            entry1.pricebook2Id = entryStandard.pricebook2Id;
            entry1.product2id = product1.id;
            entry1.unitprice = 1249.0;
            entry1.isActive = true;
            insert entry1;
            return entry1;
        }
    }

    public static Employer_Burden_Component__c createEmployerBurdenComponent(){
        Country__c countryRecord = createCountryIfMissing(true);
        Employer_Burden_Component__c ebc = new Employer_Burden_Component__c(
            Name = 'EBC-Test',
            Country__c = countryRecord.Id,
            Approval_Status__c = null,
            Discontinued__c = false,
            Effective_Date__c = System.today().addDays(10)
        );
        return ebc;
    }
}