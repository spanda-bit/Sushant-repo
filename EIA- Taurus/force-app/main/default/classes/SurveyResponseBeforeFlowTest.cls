/**
 * @description       : Tests for Survey Response Before Flow
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 03-21-2024
 * @last modified by  : Maciej Konczal
 **/
@IsTest(IsParallel=true)
public class SurveyResponseBeforeFlowTest {
    @TestSetup
    static void makeData() {
        Country__c country = TestDataFactory.createCountry(True);
        Account acc = new Account(
            Name = 'Acc1',
            BillingCountry = 'United States',
            BillingStreet = '44st',
            BillingCity = 'New York',
            BillingState = 'New York',
            Top_Level_Industry__c = 'Consumer Products',
            Industry = 'Administration of Human Resource Programs',
            Client_Legal_Entity_Name__c = 'test',
            Pricing_Model__c = Consts.ACCOUNT.PRICING_MODEL.ENTERPRISE
        );
        insert acc;
    }

    @IsTest
    static void professionalOnboardingSurveySetValues() {
        String nps = '5', osat = '7';
        Survey_Response__c survey = getSurveyResponse(Consts.SURVEY_RESPONSE.TYPE.PROFESSIONAL_ONBOARDING);
        survey.NPS__c = Decimal.valueOf(nps);
        survey.OSAT__c = Decimal.valueOf(osat);
        insert survey;

        Survey_Response__c surveyCheck = [
            SELECT Satisfied_with_onboarding_experience__c, How_likely_are_you_to_recommend_G_P__c
            FROM Survey_Response__c
            WHERE Id = :survey.Id
        ];

        Assert.areEqual(osat, surveyCheck.Satisfied_with_onboarding_experience__c);
        Assert.areEqual(nps, surveyCheck.How_likely_are_you_to_recommend_G_P__c);

        nps = '2';
        osat = '5';
        survey.NPS__c = Decimal.valueOf(nps);
        survey.OSAT__c = Decimal.valueOf(osat);

        Test.startTest();
        update survey;
        Test.stopTest();

        surveyCheck = [
            SELECT Satisfied_with_onboarding_experience__c, How_likely_are_you_to_recommend_G_P__c
            FROM Survey_Response__c
            WHERE Id = :survey.Id
        ];

        Assert.areEqual(osat, surveyCheck.Satisfied_with_onboarding_experience__c);
        Assert.areEqual(nps, surveyCheck.How_likely_are_you_to_recommend_G_P__c);
    }

    @IsTest
    static void professionalOffboardingSurveySetValues() {
        String nps = '5', osat = '7';
        Survey_Response__c survey = getSurveyResponse(Consts.SURVEY_RESPONSE.TYPE.PROFESSIONAL_OFFBOARDING);
        survey.NPS__c = Decimal.valueOf(nps);
        survey.OSAT__c = Decimal.valueOf(osat);
        insert survey;

        Survey_Response__c surveyCheck = [
            SELECT Satisfied_with_offboarding_experience__c, How_likely_are_you_to_recommend_G_P__c
            FROM Survey_Response__c
            WHERE Id = :survey.Id
        ];

        Assert.areEqual(osat, surveyCheck.Satisfied_with_offboarding_experience__c);
        Assert.areEqual(nps, surveyCheck.How_likely_are_you_to_recommend_G_P__c);

        nps = '2';
        osat = '5';
        survey.NPS__c = Decimal.valueOf(nps);
        survey.OSAT__c = Decimal.valueOf(osat);

        Test.startTest();
        update survey;
        Test.stopTest();

        surveyCheck = [
            SELECT Satisfied_with_offboarding_experience__c, How_likely_are_you_to_recommend_G_P__c
            FROM Survey_Response__c
            WHERE Id = :survey.Id
        ];

        Assert.areEqual(osat, surveyCheck.Satisfied_with_offboarding_experience__c);
        Assert.areEqual(nps, surveyCheck.How_likely_are_you_to_recommend_G_P__c);
    }

    @IsTest
    static void postServiceSurveySetValues() {
        String osat = '7';
        Survey_Response__c survey = getSurveyResponse(Consts.SURVEY_RESPONSE.TYPE.POST_SERVICE);
        survey.Satisfied_with_Customer_Support_Team__c = osat;
        insert survey;

        Survey_Response__c surveyCheck = [
            SELECT OSAT__c
            FROM Survey_Response__c
            WHERE Id = :survey.Id
        ];

        Assert.areEqual(osat, String.valueOf(surveyCheck.OSAT__c));

        osat = '3';
        survey.Satisfied_with_Customer_Support_Team__c = osat;

        Test.startTest();
        update survey;
        Test.stopTest();

        surveyCheck = [
            SELECT OSAT__c
            FROM Survey_Response__c
            WHERE Id = :survey.Id
        ];

        Assert.areEqual(osat, String.valueOf(surveyCheck.OSAT__c));
    }

    private static Survey_Response__c getSurveyResponse(String type) {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        return new Survey_Response__c(Account__c = acc.Id, Survey_Type__c = type);
    }
}