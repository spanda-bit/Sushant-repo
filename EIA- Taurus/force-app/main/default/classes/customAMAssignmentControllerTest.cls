@isTest(IsParallel=true)
public class customAMAssignmentControllerTest {

    @TestSetup
    static void setUp() {
        Account acc = TestDataFactory.createAccount('Test Account', 'USD', 'Meridian Core',True);

    }


    @isTest static void getTypeTrueTest(){
        test.startTest();
        Account acc = [SELECT Id, Name, Type FROM Account WHERE Name = 'Test Account'];
        acc.Type = 'Client';
        update acc;
        
        Boolean flag = customAMAssignmentController.getType(acc.Id);
        
        system.assertEquals(true, flag);
        
        test.stopTest();
    }
    
    @isTest static void getTypeFalseTest(){
        test.startTest();

        Account acc = [SELECT Id, Name, Type FROM Account WHERE Name = 'Test Account'];
        acc.Type = 'Prospect';
        update acc;
        
        Boolean flag = customAMAssignmentController.getType(acc.Id);
        
        system.assertEquals(false, flag);
        
        test.stopTest();
    }
    
    @isTest static void updateAccTierTest(){
        test.startTest();
        
        User u = [SELECT Id, Name FROM User WHERE Name = 'Marketing Operations' LIMIT 1];

        Account accBefore = [SELECT Id, Name, Type, Tier_Level__c FROM Account WHERE Name = 'Test Account'];

        accBefore.Tier_Level__c = 'Tier 2';
        update accBefore;
        
        customAMAssignmentController.updateAcc(accBefore.Id);
        
        Account accAfter = [SELECT Id, AM_Assignment_components_met__c, Proffesional_Account_Manager__c, Tier_Level__c FROM Account WHERE Id = :accBefore.Id];
        
        system.assertEquals(true, accAfter.AM_Assignment_components_met__c);
        system.assertEquals(u.Id, accAfter.Proffesional_Account_Manager__c);
        system.assertEquals('Tier 2', accAfter.Tier_Level__c);
        
        test.stopTest();
    }
    
    @isTest static void updateAccNoTierTest(){
        test.startTest();
        
        User u = [SELECT Id, Name FROM User WHERE Name = 'Marketing Operations' LIMIT 1];

        Account accBefore = [SELECT Id, Name, Type, Tier_Level__c FROM Account WHERE Name = 'Test Account'];
        
        customAMAssignmentController.updateAcc(accBefore.Id);
        
        Account accAfter = [SELECT Id, AM_Assignment_components_met__c, Proffesional_Account_Manager__c, Tier_Level__c FROM Account WHERE Id = :accBefore.Id];
        
        system.assertEquals(true, accAfter.AM_Assignment_components_met__c);
        system.assertEquals(u.Id, accAfter.Proffesional_Account_Manager__c);
        system.assertEquals('Tier 4', accAfter.Tier_Level__c);
        
        test.stopTest();
    }

}