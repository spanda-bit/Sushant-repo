@isTest
public class BatchUpdateCountryfromKnowledgeTest {
	@testSetup static void testSetup(){

        test.startTest();
        Country__c countryTestRecord = new Country__c(
            Name = 'GPCountry', 
            CurrencyIsoCode = 'EUR',  
            ISO_2_Code__c = 'FR',
            Active__c = true,
        	G_P_Entity__c = 'Entity Live',
            Region__c = 'EMEA',
            GP_Active_in_CPQ__c = 'Yes',
            Local_Currency__c = 'EUR',
            GP_Long_Payroll__c = 'Possible',
            GP_Backdating__c = 'Not Possible',
            GP_Sign_on_bonus__c = 'Yes - Taxed at payroll rate',
            Part_time_Contract__c = 'Not Possible',
            Payroll_Frequency__c = 'Monthly',
            GP_Automated_Transactions__c = 'Live',
            GP_Automated_Payroll_Enrollment__c = 'Live',
            GP_Automated_Benefits_Enrollment__c = 'LIVE for customers',
            GP_Visa_Supported__c = 'Yes - with restrictions',
            GP_Visa_Supported_by__c = 'In-house HRS',
            GP_Employment_Contract_Generation_Method__c = 'ECG',
            GP_In_Globalpedia_Customer_View__c = 'Yes',
            GP_Equity__c = 'Supported',
            GP_Supported_Equity_Types__c = 'NQSO (Non-Qual Stock Option)',
            GP_Background_Check__c = 'Not Live',
            GP_VAT_charged__c = 'No',
            GP_VAT_rate_charged_by_G_P__c = 0,
            GP_Contract_template_Parttime_drafted__c = 'No',
            GP_Supplemental_Benefits_Offered__c = 'No',
            GP_Notes__c = 'test',
            Is_Country_Specialist_Based_Locally__c = 'Yes',
            Entity_Ready_to_onboard_professionals__c = 'Yes',
            GP_Extra_days_for_the_onboarding_process__c = 'test',
            GP_Collective_Bargaining_Agreement_CBA__c = 'No',
            GP_Recruit_Available__c = 'Yes',
            GP_Contractors_Available__c = 'Yes',
            GP_Country_Territory_or_Province__c = 'Country',
            Country_Specialist__c = UserInfo.getUserId()
        );
        INSERT countryTestRecord;
        //Create draft knowledge article with record type != to release notes
        Knowledge__kav newKnowledgeTestRecord = new Knowledge__kav();
        
        List<RecordType> recTypes = [SELECT Id FROM RecordType WHERE Name = 'Country'];
        String recTypeId = recTypes[0].Id;

        newKnowledgeTestRecord.RecordTypeId = recTypeId;
        newKnowledgeTestRecord.Title = 'Test No KAR Non Release 1st Version';
        newKnowledgeTestRecord.UrlName = 'Test-No-KAR-Non-Release-1st-Version';
        newKnowledgeTestRecord.GP_Entity__c = 'Entity Live';
        newKnowledgeTestRecord.Region__c = 'EMEA';
        newKnowledgeTestRecord.Active_in_CPQ__c = 'Yes';
        newKnowledgeTestRecord.Active_in_CPQ__c = 'Yes';
        newKnowledgeTestRecord.Local_Currency__c = 'EUR';
        newKnowledgeTestRecord.Long_Payroll__c = 'Possible';
        newKnowledgeTestRecord.Backdating__c = 'Not Possible';
        newKnowledgeTestRecord.Sign_on_bonus__c = 'Yes - Taxed at payroll rate';
        newKnowledgeTestRecord.Part_time_Contract__c = '';
        newKnowledgeTestRecord.Payroll_Frequency__c = 'Monthly';
        newKnowledgeTestRecord.Automated_Transactions__c = 'Not Live';
        newKnowledgeTestRecord.Automated_Payroll_Enrollment__c = 'Not Live';
        newKnowledgeTestRecord.Automated_Benefits_Enrollment__c = 'NA';
        newKnowledgeTestRecord.Visa_Supported__c = 'No';
        newKnowledgeTestRecord.Visa_Supported_by__c = 'N/A';
        newKnowledgeTestRecord.Employment_Contract_Generation_Method__c = 'NHF';
        newKnowledgeTestRecord.In_Globalpedia_Customer_View__c = 'Yes';
        newKnowledgeTestRecord.Equity__c = 'Not Supported';
        newKnowledgeTestRecord.Supported_Equity_Types__c = 'None';
        newKnowledgeTestRecord.Background_Check__c = 'Not Live';
        newKnowledgeTestRecord.VAT_charged__c = 'Yes';
        newKnowledgeTestRecord.VAT_rate_charged_by_G_P__c = 20;
        newKnowledgeTestRecord.Contract_template_for_Part_time_drafted__c = 'No';
        newKnowledgeTestRecord.Supplemental_Benefits_Offered__c = 'No';
        newKnowledgeTestRecord.Notes__c = 'test';
        newKnowledgeTestRecord.Is_Country_Specialist_Based_Locally__c = '';
        newKnowledgeTestRecord.Entity_Ready_to_onboard_professionals__c = 'Yes';
        newKnowledgeTestRecord.Extra_days_for_the_onboarding_process__c = 'N/A';
        newKnowledgeTestRecord.Collective_Bargaining_Agreement_CBA__c = 'No';
        newKnowledgeTestRecord.Recruit_Available__c = '';
        newKnowledgeTestRecord.Contractors_Available__c = '';
        newKnowledgeTestRecord.Country_Territory_or_Province__c = 'Country';
        newKnowledgeTestRecord.Country_Specialist__c = UserInfo.getUserId();        
        newKnowledgeTestRecord.country_record__c = countryTestRecord.Id;
        INSERT newKnowledgeTestRecord;
        test.stopTest();
    }
    @isTest static void testMethod1() {
        Test.startTest();
        Knowledge__kav knowledgeTestRecord = [SELECT Id,KnowledgeArticleId,GP_Entity__c,Published__c,PublishStatus,ValidationStatus,Country_Record__r.name,Country_Record__c FROM Knowledge__kav limit 1];
        Country__c country = [SELECT Id,Local_Currency__c,CurrencyIsoCode,Active__c,ISO_2_Code__c FROM Country__c WHERE Id =: knowledgeTestRecord.Country_Record__c];
        KbManagement.PublishingService.publishArticle(knowledgeTestRecord.KnowledgeArticleId, true);
        Knowledge__kav publishedknowledgeTestRecord = [SELECT Id,KnowledgeArticleId,GP_Entity__c,Published__c,PublishStatus,ValidationStatus,Country_Record__r.name,Country_Record__c FROM Knowledge__kav where PublishStatus='online' limit 1];
        System.schedule('TestBatchScheduler', '0 0 * * * ?', new BatchUpdateCountryfromKnowledge(0));
        System.assertEquals('Online', publishedknowledgeTestRecord.PublishStatus);
        Test.stopTest();
    }
}