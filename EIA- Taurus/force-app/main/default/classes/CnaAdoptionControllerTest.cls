@isTest(IsParallel=true)
public class CnaAdoptionControllerTest { 
    
    @TestSetup
    static void testSetupData() {
        // Setup test data
        Account testAccount = TestDataFactory.createAccount('USD', 'Meridian Core', true);
        Customer_Adoption__c testCnaAdoption = new Customer_Adoption__c(
            Account__c = testAccount.Id,
            //Expected_CSM_Adoption_Successful_date_up__c = Date.today(),
            Current_Stage_Length__c = 10,
            //Due_Date__c = Date.today(),
            SE_Confirmed_Access_to_GPP__c = 'Yes',
            SE_Confirmed_Banking_Details__c = 'Yes',
            SE_GMP_Call_Scheduled__c = 'Yes',
            SE_Internal_Handoff_Complete__c = 'Yes',
            Stage__c = 'SE Adoption'
        );
        insert testCnaAdoption;
        
    }
    @isTest
    static void testGetRelatedCnaRecord() {
        list<Account> testAccount =[select id from Account limit 1];
        list<Customer_Adoption__c> testCnaAdoption =[select id from Customer_Adoption__c where Account__c =:testAccount[0].Id];
        // Call the method
        Test.startTest();
        Customer_Adoption__c result = CnaAdoptionController.getRelatedCnaRecord(testAccount[0].Id);
        Test.stopTest();
        // Verify the results
        System.assertNotEquals(null, result, 'CNA Adoption record should not be null');
        System.assertEquals(testCnaAdoption[0].Id, result.Id, 'Returned record ID should match the inserted record ID');
    }
    @isTest
    static void testGetRelatedCnaRecord2() {
        // Setup test data
         list<Account> testAccount =[select id from Account limit 1];
         list<Customer_Adoption__c> testCnaAdoption =[select id from Customer_Adoption__c where Account__c =:testAccount[0].Id];
         delete testCnaAdoption;
        // Call the method
        Test.startTest();
        Customer_Adoption__c result = CnaAdoptionController.getRelatedCnaRecord(testAccount[0].Id);
        Test.stopTest();
        // Verify the results
        System.assertEquals(null, result, 'CNA Adoption record should not be null');
    }
    @isTest
    static void testGetStageFieldsLoad() {
        List<CNA_Stage_Fields__mdt> result = CnaAdoptionController.getStageFieldsLoad('SE Adoption');
        List<Customer_Adoption_Stage__mdt> result2 = CnaAdoptionController.getStageNames();
        
    }
    
}
// test added by apeksha
// test added by apeksha in flosum org