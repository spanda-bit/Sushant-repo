@IsTest(IsParallel=false)
public class DisableUsersJobTest {
    @testSetup
    static void setup() {
        Auto_Disable_Users_Settings__c settings = Auto_Disable_Users_Settings__c.getOrgDefaults();
        //set deactivation and notification days in order to get only tests users, other
        //otherwise, almost all the users in the org will be returned even if we use seeAllData=false
        settings.Deactivation_Days__c = 50 * 365;
		settings.Notification_Days__c = 50 * 365;
        settings.users_to_notify_Group__c = 'Users_to_Notify_groupTest';
        settings.users_to_skip_group__c = 'Users_to_Never_DeactivateTest';
        upsert settings Auto_Disable_Users_Settings__c.Id;
        
        Group userToNotifyGroup = new Group(
            Name = 'Users_to_Notify_group',
            DeveloperName = 'Users_to_Notify_groupTest',
            Type = 'Regular'
        );
        Group userToNeverDeactivateGroup = new Group(
            Name = 'Users_to_Never_Deactivate',
            DeveloperName = 'Users_to_Never_DeactivateTest',
            Type = 'Regular'
        );
        
        insert new List<Group>{ userToNotifyGroup, userToNeverDeactivateGroup };
            
            Profile profile = [SELECT Id FROM Profile WHERE Name = 'ITAdmin'];
        
        User user1 = new User(
            Email = 'randomtest1@random.com',
            UserName = 'testuser1e12r@test.com',
            LastName = 'admin1',
            Alias = 'admin1',
            ProfileId = profile.Id,
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            Country = 'India',
            IsActive = true,
            FederationIdentifier = UUID.randomUUID().toString()+'@random.invalid.com',
            EmployeeNumber ='001052'
        );
        User user2 = new User(
            Email = 'randomtest2@random.com',
            UserName = 'testuser2wq@test.com',
            LastName = 'admin2',
            Alias = 'admin2',
            ProfileId = profile.Id,
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            Country = 'India',
            IsActive = true,
            FederationIdentifier = UUID.randomUUID().toString()+'@random.invalid.com',
            EmployeeNumber ='001052'
        );
        
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert new List<User>{ user1, user2 };
                }
        Test.setCreatedDate(user1.Id, Date.today().addDays(-51 * 365));
        Test.setCreatedDate(user2.Id, Date.today().addDays(-51 * 365));
        
        System.runAs(new User(Id = UserInfo.getUserId())) {
            GroupMember userToNeverDeactivateGroupMember = new GroupMember(
                GroupId = userToNeverDeactivateGroup.Id,
                UserOrGroupId = user1.Id
            );
            GroupMember userToNotifyGroupMember = new GroupMember(
                GroupId = userToNotifyGroup.Id,
                UserOrGroupId = user2.Id
            );
            insert new List<GroupMember>{ userToNeverDeactivateGroupMember, userToNotifyGroupMember };
                }
    }
    
    @isTest
    static void testDisableUsers() {
        // when
        Test.startTest();
        DisableUsersJob.disableUsers();        
        Integer invocations = Limits.getEmailInvocations();
        Test.stopTest();
        
        // then
        User user1 = [SELECT Id, IsActive FROM User WHERE Email = 'randomtest1@random.com'];
        Assert.isTrue(user1.IsActive, 'user 1 was deactivated');
        
        User user2 = [SELECT Id, IsActive FROM User WHERE Email = 'randomtest2@random.com'];
        Assert.isFalse(user2.IsActive, 'user 2 was not deactivated');
        
        //Validate email notification
        system.assert(invocations == 1, 'An email should be sent');
    }
}