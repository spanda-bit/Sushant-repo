@isTest(IsParallel=true)
public class EBC_CloneHelperTest {
    private static Employer_Burden_Component__c ebc;

    @TestSetup
    static void createTestData(){
        Employer_Burden_Component__c ebc = TestDataFactory.createEmployerBurdenComponent();
        ebc.Effective_Date__c = System.today();
        ebc.Expiry_Date__c = System.today().addDays(300);
        ebc.Approval_Status__c = 'Approved';
        ebc.Custom_Note__c = 'Testing 123';
        insert ebc;
    }

    private static void retrieveTestData(){
        ebc = [SELECT Id, 
            Effective_Date__c, 
            Expiry_Date__c, 
            Approval_Status__c, 
            Custom_Note__c  
            FROM Employer_Burden_Component__c 
            LIMIT 1];
    }

    @isTest 
    private static void test_cloneEmployerBurdenComponent(){
        retrieveTestData();
        Test.startTest();
        Employer_Burden_Component__c clonedEBC = EBC_CloneHelper.cloneEBCLWC(ebc.Id);
        Test.stopTest();

        System.assertEquals(ebc.Custom_Note__c, clonedEBC.Custom_Note__c, 'The field value was not cloned as expected');
        System.assertEquals(ebc.Id, clonedEBC.Prior_Employer_Burden_Component_Record__c, 'The field value was not populated as expected');
        System.assertEquals(null, clonedEBC.Effective_Date__c, 'The field value was not cleared as expected');
        System.assertEquals(null, clonedEBC.Expiry_Date__c, 'The field value was not cleared as expected');
        System.assertEquals(null, clonedEBC.Approval_Status__c, 'The field value was not cleared as expected'); 
    }

    // @isTest
    // private static void test_fieldQuery(){
    //     Test.startTest();
    //     List<String> fieldNames = EBC_CloneHelper.getDialogueFieldNames();
    //     Test.stopTest();

    //     System.assert(fieldNames.size() > 0, 'No fields were returned for the update dialogue');
    // }
}