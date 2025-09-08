@isTest(IsParallel=true)
public class PublishRelationshipInvocalble_test {
    
    @TestSetUp
    static void setUp(){
        Country__c country = TestDataFactory.createCountry(True);
    }
    
    // Helper method to create test data
    private static void createTestData() {
        List<Unpublished_Survey_Response__c> unpublishList = new List<Unpublished_Survey_Response__c>();
        List<Account> accounts = new List<Account>();
        List<Contact> contacts = new List<Contact>();
        
        for (Integer i = 0; i < 10; i++) {
            accounts.add(TestDataFactory.createAccount('Test '+i, 'USD', 'Meridian Core',false));
        }
        
        for (Integer i = 0; i < 10; i++) {
            contacts.add(new Contact(LastName = 'Test contact ' + i));
        }
        
        insert accounts;
        insert contacts;
        
        for (Integer i = 0; i < 10; i++) {
            Unpublished_Survey_Response__c unpublish = new Unpublished_Survey_Response__c(
                Account__c = accounts[i].id,
                Contact__c = contacts[i].id,
                G_P_aligns_with_our_strategic_goals__c = 1,
                Map_G_P_is_Top_EOR_Choice__c = 'true',
                Map_G_P_Meets_Company_s_Needs__c = 'true',
                Map_G_P_Platform_is_User_Friendly__c = 'true',
                G_P_s_global_onboarding_met_expectations__c = 4,
                G_P_supports_our_business_growth__c = 4,
                GP_chat_self_service_are_helpful__c = 4,
                How_can_G_P_improve_onboarding__c = 'More resources',
                How_often_utilize_G_P_chat_self_service__c = 'Once a Week',
                Map_Contact_G_P_Support_for_Inquiries__c = 'true',
                Map_CSM_Communicated_Effectively__c = 'true',
                Map_CSM_Is_Strategic_Partner__c = 'true',
                Map_CSM_Provided_Solutions_Effectively__c = 'true',
                Map_Questions_Satisfactorily_Answered__c = 'true',
                Map_Recommend_My_CSM__c = 'true',
                Map_Timely_Responses_To_My_Queries__c = 'true',
                Map_Use_G_P_For_Entity_Setup__c = 'true',
                Map_Use_G_P_for_Ongoing_Entity_Mgmt__c = 'true',
                Map_Use_G_P_s_HR_Advisory_Services__c = 'true',
                Map_Use_GP_Meridian_Contractor_Hiring__c = 'true',
                NPS_Number__c = 9,
                Products_services_to_learn_more_about__c = 'Entity Setup',
                Relationship_Survey_Analysis__c = 'Analysis 1',
                Salesforce_Survey__c = true,
                Specify_reason_you_chose_to_work_with_GP__c = 'Reason',
                Suggestions_for_your_CSM_s_improvement__c = 'Suggestion',
                Suggestions_to_align_G_P_with_your_goals__c = 'Suggestion',
                Suggestions_to_improve_self_help_tools__c = 'Suggestion',
                Suggestions_to_improve_support_tickets__c = 'Suggestion',
                Map_CSM_Responded_Timely_to_Queries__c = 'true',
                Top_3_reasons_you_chose_to_work_with_GP__c = 'Something Else',
                What_else_can_G_P_aid_growth__c = 'Growth',
                What_increases_future_GP_business__c = 'Business',
                See_yourself_GP_use_in_6_months__c = 'More',
                Account_Manager__c = 'testManager',
                Blank_NPS_Number__c = true,
                Survey_Type__c = 'Relationship',
                Date_Response_Received__c = Date.today(),
                Date_Survey_Sent__c = Date.today().addDays(-7),
                Publish__c = false
            );
            unpublishList.add(unpublish);
        }
        
        insert unpublishList;
    }
    
    @isTest
    static void testPublishRelationshipInvocable() {
        // Start a test context
        Test.startTest();
        
        // Create test data
        createTestData();
        
        // Execute the Invocable
        PublishRelationshipInvocable.invokeBatch();
        
        // End the test context
        Test.stopTest();
        
        // Verify the results
        List<Unpublished_Survey_Response__c> unpublishList = [SELECT Id, Publish__c FROM Unpublished_Survey_Response__c];
        for (Unpublished_Survey_Response__c unpublish : unpublishList) {
            System.assertEquals(true, unpublish.Publish__c, 'Publish__c should be true');
        }
        
        List<Survey_Response__c> publishList = [SELECT Id, USR__c FROM Survey_Response__c];
        System.assertEquals(10, publishList.size(), 'There should be 10 Survey_Response__c records');
    }
}