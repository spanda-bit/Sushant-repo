// 2024-08-07 refactor made by Andres Canavesi: calling TestDataFactory.createUserByProfile instead of "new User(...)"
@IsTest(IsParallel=false)
public class UserTriggerHandlerTest {
    
    @IsTest
    static void addPermissionSetTrueTest(){
        Test.startTest();
        User u = TestDataFactory.createUserByProfile('GP Standard', true);
        //Query for permissionSetAssignment
        List<PermissionSetAssignment> psaUser = [SELECT Id FROM PermissionSetAssignment WHERE AssigneeId = :u.Id];
        //Assert permissionSetAssignment
        System.assert(psaUser.size() > 1);
        Test.stopTest();
    }
    
    @IsTest
    static void addPermissionSetFalseTest(){        
        Test.startTest();
        User u = TestDataFactory.createUserByProfile('GP Knowledge', true);
        //Query for permissionSetAssignment
        List<PermissionSetAssignment> psaUser = [SELECT Id, AssigneeId, Assignee.Name, PermissionSetId, PermissionSet.Name 
                                                 FROM PermissionSetAssignment WHERE AssigneeId = :u.Id];
        //Assert permissionSetAssignment
        System.assert(psaUser.size() == 1);
        Test.stopTest();
    }
    
    /*changes related to EIA-3559 start*/
    @IsTest
    static void handleDelegatedApproverAssingment(){
        Test.startTest();
        Profile p = [SELECT Id FROM Profile WHERE Name='GP Knowledge']; 
        List<User> testUserList = new List<User>();
       
        User testDelegatedApproverUser = TestDataFactory.createUserByProfile('GP Knowledge', false);
        testDelegatedApproverUser.Email = 'tuser@testorg.com';
        testDelegatedApproverUser.UserName = 'tuser3@globalization-partners.com';
        testUserList.add(testDelegatedApproverUser);
                
        User testDelegatedApproverUser1 = TestDataFactory.createUserByProfile('GP Knowledge', false);
        testDelegatedApproverUser1.Email = 'tuser@testorg.com';
        testDelegatedApproverUser1.UserName = 'tuser4@globalization-partners.com';
        testDelegatedApproverUser1.C_Level_Approver__c = true;        
        testUserList.add(testDelegatedApproverUser1);

        insert testUserList;

        User testApproverUser = TestDataFactory.createUserByProfile('GP Knowledge', false);
        testApproverUser.Email = 'tuser@testorg.com';
        testApproverUser.UserName = 'tuser5@globalization-partners.com';
        testApproverUser.DelegatedApproverId = testUserList[0].Id;
        
        //Insert new user
        insert testApproverUser;
        try{
            testApproverUser.DelegatedApproverId = testUserList[1].Id;
            update testApproverUser;
        } catch(Exception e){
            System.debug('Test VR ERROR: '+e.getMessage());
        }
        User testApproverUserUpdated = [Select Id,DelegatedApproverId from User where Id = :testApproverUser.Id];
        System.Assert(testUserList[1].Id == testApproverUserUpdated.DelegatedApproverId);
        Test.stopTest();
    }
    
    @IsTest
    static void handleDelegatedApproverAssingment1(){
        
        Test.startTest();
        User testDelegatedApproverUser = TestDataFactory.createUserByProfile('GP Knowledge', false);
        testDelegatedApproverUser.Email = 'tuser@testorg.com';
        testDelegatedApproverUser.UserName = 'tuser6@globalization-partners.com';
        testDelegatedApproverUser.C_Level_Approver__c = true;
        
        //Insert new user
        insert testDelegatedApproverUser;
        
        User testApproverUser = TestDataFactory.createUserByProfile('GP Knowledge', false);
        testApproverUser.Email = 'tuser@testorg.com';
        testApproverUser.UserName = 'tuser7@globalization-partners.com';
        testApproverUser.DelegatedApproverId = testDelegatedApproverUser.Id;
        
        try{
            insert testApproverUser;
        }catch(Exception e){
            System.debug('Test VR ERROR: '+e.getMessage());
        }
        List<User> testApproverUserWithDelegatedApprovers = [SELECT Id,DelegatedApproverId FROM User 
                                                             WHERE DelegatedApproverId =: testDelegatedApproverUser.Id];
        System.debug('110> '+testApproverUserWithDelegatedApprovers.size());
        System.Assert(testApproverUserWithDelegatedApprovers.size() == 1);
        Test.stopTest();
    }
}