//EIA-4809
@isTest(IsParallel=false)
public class UserTriggerTest {
    @isTest
    static void TestUserCreation(){
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator' limit 1];
        User newUser = new User();
        newUser.FirstName = 'Testing';
        newUser.LastName = 'Trigger';
        newUser.Email = 'testing@g-p.com';
        newUser.ProfileId = prof.Id;
        newUser.Alias = 'test';
		newUser.EmailEncodingKey='UTF-8'; 
        newUser.LanguageLocaleKey='en_US';
        newUser.LocaleSidKey='en_US';
        newUser.TimeZoneSidKey='America/Los_Angeles';
        newUser.Username='testtrigger@g-p.com';
        newUser.Country = 'United States';
        newUser.FederationIdentifier = UUID.randomUUID().toString()+'@random.invalid.com';
        newUser.EmployeeNumber ='001052';
        Test.startTest();
        insert newUser;
        Test.stopTest();
    }

}