global class PublishRelationshipInvocable implements Database.Batchable<SObject>, Database.Stateful{
	// Invocable method to start the batch process
    @InvocableMethod(label='UnpublishedIds' description='Publish Unpublished Relationship Records' category='Unpublished_Survey_Response__c')
    public static void invokeBatch() {
        PublishRelationshipInvocable batch = new PublishRelationshipInvocable();
        Database.executeBatch(batch);
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        // Query to select the Unpublished Survey Responses
        return Database.getQueryLocator([
            SELECT Id, Account__c, Contact__c, G_P_aligns_with_our_strategic_goals__c, Map_G_P_is_Top_EOR_Choice__c,
                   Map_G_P_Meets_Company_s_Needs__c, Map_G_P_Platform_is_User_Friendly__c, G_P_s_global_onboarding_met_expectations__c,
                   G_P_supports_our_business_growth__c, GP_chat_self_service_are_helpful__c, How_can_G_P_improve_onboarding__c, How_often_utilize_G_P_chat_self_service__c,
                   Map_Contact_G_P_Support_for_Inquiries__c, Map_CSM_Communicated_Effectively__c, Map_CSM_Is_Strategic_Partner__c, Map_CSM_Provided_Solutions_Effectively__c,
                   Map_Questions_Satisfactorily_Answered__c, Map_Recommend_My_CSM__c, Map_Timely_Responses_To_My_Queries__c, Map_Use_G_P_For_Entity_Setup__c,
                   Map_Use_G_P_for_Ongoing_Entity_Mgmt__c, Map_Use_G_P_s_HR_Advisory_Services__c, Map_Use_GP_Meridian_Contractor_Hiring__c, NPS_Number__c,
                   Products_services_to_learn_more_about__c, Relationship_Survey_Analysis__c, Salesforce_Survey__c, Specify_reason_you_chose_to_work_with_GP__c, Suggestions_for_your_CSM_s_improvement__c,
                   Suggestions_to_align_G_P_with_your_goals__c, Suggestions_to_improve_self_help_tools__c, Suggestions_to_improve_support_tickets__c, Map_CSM_Responded_Timely_to_Queries__c,
                   Top_3_reasons_you_chose_to_work_with_GP__c, What_else_can_G_P_aid_growth__c, What_increases_future_GP_business__c, See_yourself_GP_use_in_6_months__c,
                   Account_Manager__c, Blank_NPS_Number__c, Survey_Type__c, Date_Response_Received__c, Date_Survey_Sent__c, CSAT_Number__c
            FROM Unpublished_Survey_Response__c WHERE Publish__c = false
        ]);
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> scope) {
        List<Survey_Response__c> publishList = new List<Survey_Response__c>();
        List<Unpublished_Survey_Response__c> unpublishUpdate = new List<Unpublished_Survey_Response__c>();
        Id surveyRecordRecordType = Schema.SObjectType.Survey_Response__c.getRecordTypeInfosByName().get('Relationship').getRecordTypeId();
        
        for (Unpublished_Survey_Response__c unpublish : (List<Unpublished_Survey_Response__c>) scope) {
            unpublish.Publish__c = true;
            unpublishUpdate.add(unpublish);

            Survey_Response__c newSurveyResponse = new Survey_Response__c(
                recordtypeid = surveyRecordRecordType,
                Account__c = unpublish.Account__c,
                Contact__c = unpublish.Contact__c,
                G_P_aligns_with_our_strategic_goals__c = unpublish.G_P_aligns_with_our_strategic_goals__c,
                G_P_is_my_top_EOR_choice__c = unpublish.Map_G_P_is_Top_EOR_Choice__c,
                G_P_meets_our_company_s_needs__c = unpublish.Map_G_P_Meets_Company_s_Needs__c, 
                G_P_s_platform_is_user_friendly__c = unpublish.Map_G_P_Platform_is_User_Friendly__c,
                G_P_s_global_onboarding_met_expectations__c = unpublish.G_P_s_global_onboarding_met_expectations__c,
                G_P_supports_our_business_growth__c = unpublish.G_P_supports_our_business_growth__c,
                GP_chat_self_service_are_helpful__c = unpublish.GP_chat_self_service_are_helpful__c,
                How_can_G_P_improve_onboarding__c = unpublish.How_can_G_P_improve_onboarding__c,
                How_often_utilize_G_P_chat_self_service__c = unpublish.How_often_utilize_G_P_chat_self_service__c,
                Contact_G_P_Support_for_inquiries__c = unpublish.Map_Contact_G_P_Support_for_Inquiries__c,
                My_CSM_communicated_effectively__c = unpublish.Map_CSM_Communicated_Effectively__c,
                My_CSM_is_my_strategic_business_partner__c = unpublish.Map_CSM_Is_Strategic_Partner__c,
                My_CSM_provided_solutions_effectively__c = unpublish.Map_CSM_Provided_Solutions_Effectively__c,
                My_CSM_responded_promptly_to_queries__c = unpublish.Map_CSM_Responded_Timely_to_Queries__c,
                Questions_satisfactorily_answered__c = unpublish.Map_Questions_Satisfactorily_Answered__c,
                I_d_recommend_my_CSM__c = unpublish.Map_Recommend_My_CSM__c,
                Timely_responses_to_my_queries__c = unpublish.Map_Timely_Responses_To_My_Queries__c,
                Use_G_P_for_entity_setup__c = unpublish.Map_Use_G_P_For_Entity_Setup__c,
                Use_G_P_for_ongoing_entity_mgmt__c = unpublish.Map_Use_G_P_for_Ongoing_Entity_Mgmt__c,
                Use_G_P_s_HR_advisory_services__c = unpublish.Map_Use_G_P_s_HR_Advisory_Services__c,
                Use_G_P_Meridian_Contractor_for_hiring__c = unpublish.Map_Use_GP_Meridian_Contractor_Hiring__c,
                NPS__c = unpublish.NPS_Number__c,
                Products_services_to_learn_more_about__c = unpublish.Products_services_to_learn_more_about__c,
                Relationship_Survey_Analysis__c = unpublish.Relationship_Survey_Analysis__c,
                Salesforce_Survey__c = unpublish.Salesforce_Survey__c,
                See_yourself_GP_use_in_6_months__c = unpublish.See_yourself_GP_use_in_6_months__c,
                Specify_reason_you_chose_to_work_with_GP__c = unpublish.Specify_reason_you_chose_to_work_with_GP__c,
                Suggestions_for_your_CSM_s_improvement__c = unpublish.Suggestions_for_your_CSM_s_improvement__c,
                Suggestions_to_align_G_P_with_your_goals__c = unpublish.Suggestions_to_align_G_P_with_your_goals__c,
                Suggestions_to_improve_self_help_tools__c = unpublish.Suggestions_to_improve_self_help_tools__c,
                Suggestions_to_improve_support_tickets__c = unpublish.Suggestions_to_improve_support_tickets__c,
                Top_3_reasons_you_chose_to_work_with_GP__c = unpublish.Top_3_reasons_you_chose_to_work_with_GP__c,
                What_else_can_G_P_aid_growth__c = unpublish.What_else_can_G_P_aid_growth__c,
                What_increases_future_GP_business__c = unpublish.What_increases_future_GP_business__c,
                Account_Manager__c = unpublish.Account_Manager__c,
                Blank_NPS_Number__c = unpublish.Blank_NPS_Number__c,
                Survey_Type__c = unpublish.Survey_Type__c,
                Date_Response_Received__c = unpublish.Date_Response_Received__c,
                USR__c = unpublish.Id,
                Date_Survey_Sent__c = unpublish.Date_Survey_Sent__c,
                OSAT__c = unpublish.CSAT_Number__c
            );

            publishList.add(newSurveyResponse);
        }

        if (!publishList.isEmpty()) {
            insert publishList;
        }
        if (!unpublishUpdate.isEmpty()) {
            update unpublishUpdate;
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        // Optional: Any post-batch processing or logging
    }

}