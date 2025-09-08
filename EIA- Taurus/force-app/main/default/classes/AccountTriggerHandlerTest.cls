@IsTest(IsParallel=true)
public class AccountTriggerHandlerTest {

    @TestSetup
    static void setUp() {
        Account parentAccBefore = TestDataFactory.createAccount('Test Parent Account', 'USD', 'Meridian Core',True);

        Account childAcc = TestDataFactory.createAccount('Test Child Account', 'USD', 'Meridian Core',True);
        childAcc.ParentId = parentAccBefore.Id;
        update childAcc;

    }

    private static Account getAccountByName(String name){
        return [SELECT Id, Name, Child_Accounts__c, ParentId FROM Account WHERE Name = :name];
    }

    @isTest static void newChildAccountTest(){
        Test.startTest();

        Account parentAccBefore = getAccountByName('Test Parent Account');

        Account childAcc = getAccountByName('Test Child Account');
        
        Account parentAccAfter = [SELECT Id, Name, Child_Accounts__c FROM Account WHERE Id = :parentAccBefore.Id];
        
        System.assert(parentAccAfter.Child_Accounts__c != null);
        
        Test.stopTest();
    }
    
    @isTest static void updateChildAccountAddTest(){
        Test.startTest();

        Account parentAccBefore = getAccountByName('Test Parent Account');

        Account childAcc = getAccountByName('Test Child Account');

        
        childAcc.ParentId = parentAccBefore.Id;
        update childAcc;
        
        Account parentAccAfter = [SELECT Id, Name, Child_Accounts__c FROM Account WHERE Id = :parentAccBefore.Id];
        
        System.assertNotEquals(null, parentAccAfter.Child_Accounts__c);
        
        Test.stopTest();
    }
    
    @isTest static void updateChildAccountRemoveTest(){
        test.startTest();

        Account parentAccBefore = getAccountByName('Test Parent Account');

        Account childAcc = getAccountByName('Test Child Account');
        
        childAcc.ParentId = parentAccBefore.Id;
        update childAcc;
        
        Account parentAccAfter1st = [SELECT Id, Name, Child_Accounts__c FROM Account WHERE Id = :parentAccBefore.Id];
        
        system.assertNotEquals(null, parentAccAfter1st.Child_Accounts__c);
        
        childAcc.ParentId = null;
        update childAcc;
        
        Account parentAccAfter2d = [SELECT Id, Name, Child_Accounts__c FROM Account WHERE Id = :parentAccBefore.Id];
        system.assertEquals(null, parentAccAfter2d.Child_Accounts__c);
        
        test.stopTest();
    }
    
    @isTest static void updateChildAccountAddRemoveTest(){
        test.startTest();

        Account parentAcc1stBefore = TestDataFactory.createAccount('Test Parent Account 1st', 'USD', 'Meridian Core',True);
        Account parentAcc2ndBefore = TestDataFactory.createAccount('Test Parent Account 2nd', 'USD', 'Meridian Core',True);
        
        Account childAcc = getAccountByName('Test Child Account');
        
        childAcc.ParentId = parentAcc1stBefore.Id;
        update childAcc;
        
        Account parentAcc1stAfter = [SELECT Id, Name, Child_Accounts__c FROM Account WHERE Id = :parentAcc1stBefore.Id];
        
        system.assertNotEquals(null, parentAcc1stAfter.Child_Accounts__c);
        
        childAcc.ParentId = parentAcc2ndBefore.Id;
        update childAcc;
        
        Account parentAcc1stAfter2d = [SELECT Id, Name, Child_Accounts__c FROM Account WHERE Id = :parentAcc1stBefore.Id];
        Account parentAcc2ndAfter = [SELECT Id, Name, Child_Accounts__c FROM Account WHERE Id = :parentAcc2ndBefore.Id];
        
        system.assertEquals(null, parentAcc1stAfter2d.Child_Accounts__c);
        system.assertNotEquals(null, parentAcc2ndAfter.Child_Accounts__c);
        
        Test.stopTest();
    }

}