/**
 * @description       :
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 06-17-2024
 * @last modified by  : Maciej Konczal
 **/
@IsTest(IsParallel=true)
public with sharing class RelatedProfessionalsControllerTest {
    @TestSetup
    static void setup() {
        Country__c country = TestDataFactory.createCountry(True);
        Account acc = new Account(
            Name = 'Acc1',
            BillingCountry = 'United States',
            BillingCountryCode = 'US',
            BillingStreet = '44st',
            BillingCity = 'New York',
            BillingState = 'New York',
            Top_Level_Industry__c = 'Consumer Products',
            Industry = 'Administration of Human Resource Programs',
            Client_Legal_Entity_Name__c = 'test',
            Pricing_Model__c = Consts.ACCOUNT.PRICING_MODEL.ENTERPRISE
        );
        insert acc;

        insert new Country__c(
            ISO_2_Code__c = 'AR',
            GP_Legal_Entity__c = 'Globalization Partners LLC',
            Local_Currency__c = 'USD',
            Name = 'Argentina'
        );

        insert new Professional__c(
            Name = 'Test Professional',
            Professional_Status__c = 'Active',
            Country__c = 'Argentina',
            Account_Relation__c = acc.Id,
            EOR__c = true
        );
    }

    @IsTest
    static void fetchGrouppedPorfessionals() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Map<String, RelatedProfessionalsController.CountrySummary> res = RelatedProfessionalsController.getProfessionals(
            acc.Id
        );
        Assert.isFalse(res.isEmpty());
        Assert.areEqual(1, res.values().size());
        RelatedProfessionalsController.CountrySummary cs = res.values().get(0);
        Assert.areEqual(cs.isoCode2, 'ar');
        List<RelatedProfessionalsController.ByStatus> byStatusList = cs.byStatus;
        Assert.isFalse(byStatusList.isEmpty());
        Assert.areEqual(1, byStatusList.size());
        RelatedProfessionalsController.ByStatus bs = byStatusList.get(0);
        Assert.areEqual('Active', bs.status);
        Assert.areEqual(1, bs.counter);
    }

    @IsTest
    static void fetchGrouppedPorfessionalsMore() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        insert new Country__c(
            ISO_2_Code__c = 'AD',
            GP_Legal_Entity__c = 'Globalization Partners LLC',
            Local_Currency__c = 'USD',
            Name = 'Andorra'
        );

        List<Professional__c> pops = new List<Professional__c>();
        pops.add(
            new Professional__c(
                Name = 'Test Professional 2',
                Professional_Status__c = 'Active',
                Country__c = 'Andorra',
                Account_Relation__c = acc.Id,
                EOR__c = true
            )
        );
        pops.add(
            new Professional__c(
                Name = 'Test Professional 3',
                Professional_Status__c = 'Active',
                Country__c = 'Spain',
                Account_Relation__c = acc.Id,
                EOR__c = false
            )
        );
        insert pops;

        Map<String, RelatedProfessionalsController.CountrySummary> res = RelatedProfessionalsController.getProfessionals(
            acc.Id
        );

        Assert.isFalse(res.isEmpty());
        Assert.areEqual(2, res.values().size());
        RelatedProfessionalsController.CountrySummary cs = res.values().get(0);
        Assert.areEqual(cs.isoCode2, 'ad');
        List<RelatedProfessionalsController.ByStatus> byStatusList = cs.byStatus;
        Assert.isFalse(byStatusList.isEmpty());
        Assert.areEqual(1, byStatusList.size());
        RelatedProfessionalsController.ByStatus bs = byStatusList.get(0);
        Assert.areEqual('Active', bs.status);
        Assert.areEqual(1, bs.counter);
    }
}