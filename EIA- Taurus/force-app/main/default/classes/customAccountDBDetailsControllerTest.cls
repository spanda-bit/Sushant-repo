@isTest
public class customAccountDBDetailsControllerTest {

    @TestSetup
    static void setUp() {
        Account acc = TestDataFactory.createAccount('Test Account', 'USD', 'Meridian Core',True);

    }
    
   /* @isTest static void getDBRecordIdTestNotNull(){
        test.startTest();
        
        Account acc = [SELECT Id, Name, DNBoptimizer__DnBCompanyRecord__c FROM Account WHERE Name = 'Test Account'];
        
        //Create D&B related record
        DNBoptimizer__DnBCompanyRecord__c dbRec = new DNBoptimizer__DnBCompanyRecord__c();
        insert dbRec;
        String testdbId = dbRec.Id;
        
        acc.DNBoptimizer__DnBCompanyRecord__c = testdbId;
        update acc;
        
        String dbId = customAccountDBDetailsController.getDBRecordId(acc.Id);
        
        system.assertEquals(testdbId, dbId);
        
        test.stopTest();
    }*/
    
    @isTest static void getDBRecordIdTestNull(){
        test.startTest();

       /* Account acc = [SELECT Id, Name, DNBoptimizer__DnBCompanyRecord__c FROM Account WHERE Name = 'Test Account'];*/
        Account acc = [SELECT Id, Name FROM Account WHERE Name = 'Test Account'];
        String dbId = customAccountDBDetailsController.getDBRecordId(acc.Id);
        
        system.assertEquals(null, dbId);
        
        test.stopTest();
    }

}