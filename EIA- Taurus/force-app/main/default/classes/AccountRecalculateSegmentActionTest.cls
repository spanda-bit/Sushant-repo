/**
 * @description       : Unit tests for Recalculate Segment action
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 01-15-2024
 * @last modified by  : Maciej Konczal
 **/
@IsTest(IsParallel=false)
public class AccountRecalculateSegmentActionTest {
    @TestSetup
    static void makeData() {

        Id standardPricebookId = Test.getStandardPricebookId();

        Account acc = TestDataFactory.createAccount('Acc1'+GpCrmI_FakeDataGenerator.getRandomString(8), 'USD', Consts.ACCOUNT.PRICING_MODEL.ENTERPRISE, true);
        
        Cadence__c playbook=new Cadence__c(Name='CNA Playbook');
        insert playbook;

        Product2 testProduct = TestDataFactory.createProduct('Test Product'+GpCrmI_FakeDataGenerator.getRandomString(8), 'SERVICE_FEE_BASE', Acc.CurrencyIsoCode, true);
        
        PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(testProduct.Id,false);
        standardPricebookEntry.UnitPrice = 100.00;
        insert standardPricebookEntry;

        Pricebook2 testPricebook = TestDataFactory.createPriceBook('Universal Price Book',true);

        PricebookEntry testPricebookEntry = TestDataFactory.createPricebookEntry(testPricebook.id, testProduct.Id, false);
        testPricebookEntry.UnitPrice = 100.00;
        insert testPricebookEntry;

        Contact contact = TestDataFactory.createContact(acc.Id, true);
        Opportunity opp = OpportunityTest.getOpportunity(acc.Id, testPricebook.Id, contact.Id);
        opp.Post_Sale_Survey_Response_Received__c = true;
        insert opp;

        SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp.Id, acc.CurrencyIsoCode, 'Wire', acc.Pricing_Model__c, true); //OpportunityTest.getQuote(opp.Id, acc);
		
        SBQQ__QuoteLine__c ql = TestDataFactory.createRandomQuoteLine(opp.Id,testPricebookEntry.Id,false,true);
        quote.Approval_Status__c = 'Approved';
        UPDATE quote;
        opp.SBQQ__PrimaryQuote__c = quote.id;
        update opp;

        OpportunityTriggerService.OPPORTUNITY_TRIGGER_ENABLED = false;
        OpportunityTest.markAsClosedWonOpp(opp);
        OpportunityTriggerService.OPPORTUNITY_TRIGGER_ENABLED = true;

        insert OpportunityTest.getDefaultAccountSegmentsRanges();
    }

    @IsTest
    static void recalculateAccountSegment() {
        SegmentationSetingsService.mockSegmentationSettings(
            OpportunityTest.getActiveSegmentationSetting('Immediate_Headcount__c', '3-4', 5)
        );
        SegmentationSetingsService.mockSegmentationSettings(
            OpportunityTest.getActiveSegmentationSetting('Headcount__c', '31-35', 10)
        );
        SegmentationSetingsService.mockSegmentationSettings(
            OpportunityTest.getActiveSegmentationSetting('GP_Product_Demand__c', 'Yes', 1)
        );
        SegmentationSetingsService.mockSegmentationSettings(
            OpportunityTest.getActiveSegmentationSetting('Account.Pricing_Model__c', 'Enterprise', 3)
        );

        Account acc = [SELECT Segmentation_Score__c, (SELECT Id FROM Opportunities) FROM Account LIMIT 1];
        Assert.areEqual(null, acc.Segmentation_Score__c, 'Expect null.');

        Test.startTest();
        AccountRecalculateSegmentAction.RecalculateSegmentRequest req = new AccountRecalculateSegmentAction.RecalculateSegmentRequest();
        req.accountId = acc.Id;
        req.currentOppId = acc.Opportunities[0].Id;
        AccountRecalculateSegmentAction.recalculateSegment(
            new List<AccountRecalculateSegmentAction.RecalculateSegmentRequest>{ req }
        );
        Test.stopTest();

        Account accCheck = [
            SELECT
                Segmentation_Score__c,
                Account_Segment_Formula__c,
                Additional_Segmentation_Points__c,
                Customer_Lifecycle_Stage__c
            FROM Account
            LIMIT 1
        ];
        Assert.areEqual(19, accCheck.Segmentation_Score__c, 'Expect 19 points based on the mocked config.');
        Assert.areEqual(null, accCheck.Additional_Segmentation_Points__c, 'Do not expect addiotinal points.');
        Assert.areEqual(
            'Platinum',
            accCheck.Account_Segment_Formula__c,
            'Expect Platinum based on the rules in formula.'
        );
        Assert.areEqual(
            Consts.ACCOUNT.LIFECYCLE_STAGE.GROWTH,
            accCheck.Customer_Lifecycle_Stage__c,
            'Expect Growth stage.'
        );
    }
}