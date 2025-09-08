@isTest
public class CommonAuditFieldControllerTest {
    
   @isTest
    static void testFetchMetaDataRecords() { 
         
   list<Common_Audit_Table__mdt> metadatat=[select Id, MasterLabel, Field_API_Name__c, SObject_Name__c, ShouldBeAudit__c 
                                           from Common_Audit_Table__mdt where SObject_Name__c ='Customer_Adoption__c'];        
       
        Account testAccount = TestDataFactory.createAccount('USD', 'Meridian Core', true);
        //insert testAccount;
        Customer_Adoption__c  testCnaAdoption = new Customer_Adoption__c (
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
        system.debug('metadata[0].SObject_Name__c '+metadatat[0].SObject_Name__c);
        Test.startTest();
        CommonAuditFieldController.fetchMetaDataRecords(metadatat[0].SObject_Name__c); 
        
         
        // Test: Call createAuditTrail 
        Map<Id, SObject> oldRecords = new Map<Id, SObject>();
        oldRecords.put(testCnaAdoption.Id, testCnaAdoption);
        //insert testAccount;
        List<SObject> list123 = new List<SObject>();
        list123.add(testCnaAdoption);

        // Call the method
        CommonAuditFieldController.createAuditTrail(oldRecords, metadatat[0].SObject_Name__c);
        CommonAuditFieldController.createAuditTrail(list123,oldRecords, metadatat[0].SObject_Name__c);
        Test.stopTest();
    }
}