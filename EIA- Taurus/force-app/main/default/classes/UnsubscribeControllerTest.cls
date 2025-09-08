@isTest
public class UnsubscribeControllerTest {
    @testSetup
    static void setupTestData() {
        // Create a test contact
        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', Email = 'test@example.com');
        insert testContact;

        // Create an email subscription for the contact
        Email_Subscription__c testSubscription = new Email_Subscription__c(
            Email__c = testContact.Email,
            Survey_Opt_out__c = false
        );
        insert testSubscription;
    }

    @isTest
    static void testConstructorWithValidContact() {
        Contact testContact = [SELECT Id, Email FROM Contact LIMIT 1];

        Test.startTest();
        ApexPages.currentPage().getParameters().put('contactId', testContact.Id);
        UnsubscribeController controller = new UnsubscribeController();
        Test.stopTest();

        System.assertNotEquals(controller.contactId, null, 'Contact ID should be set');
        System.assertEquals(controller.isUnsubscribed, false, 'Contact should not be unsubscribed initially');
    }

    @isTest
    static void testConstructorWithAlreadyUnsubscribedContact() {
        Contact testContact = [SELECT Id, Email FROM Contact LIMIT 1];
        Email_Subscription__c testSubscription = [SELECT Id FROM Email_Subscription__c WHERE Email__c = :testContact.Email LIMIT 1];
        testSubscription.Survey_Opt_out__c = true;
        update testSubscription;

        Test.startTest();
        ApexPages.currentPage().getParameters().put('contactId', testContact.Id);
        UnsubscribeController controller = new UnsubscribeController();
        Test.stopTest();

        System.assertEquals(controller.isUnsubscribed, true, 'Contact should be marked as unsubscribed');
    }

    @isTest
    static void testConstructorWithMissingEmailSubscription() {
        // Create a test contact without an email subscription
        Contact testContact = new Contact(FirstName = 'NoSub', LastName = 'User', Email = 'nosub@example.com');
        insert testContact;

        Test.startTest();
        ApexPages.currentPage().getParameters().put('contactId', testContact.Id);
        UnsubscribeController controller = new UnsubscribeController();
        Test.stopTest();

        System.assertEquals(controller.isUnsubscribed, false, 'Contact should not be unsubscribed if no Email_Subscription__c exists');
    }

    @isTest
    static void testProcessUnsubscribe() {
        Contact testContact = [SELECT Id, Email FROM Contact LIMIT 1];

        Test.startTest();
        ApexPages.currentPage().getParameters().put('contactId', testContact.Id);
        UnsubscribeController controller = new UnsubscribeController();
        controller.optOut = true;
        controller.processUnsubscribe();
        Test.stopTest();

        Email_Subscription__c updatedSubscription = [SELECT Survey_Opt_out__c FROM Email_Subscription__c WHERE Email__c = :testContact.Email LIMIT 1];
        System.assertEquals(updatedSubscription.Survey_Opt_out__c, true, 'Contact should be unsubscribed');
    }

    @isTest
    static void testProcessUnsubscribeWithNoEmail() {
        Test.startTest();
        UnsubscribeController controller = new UnsubscribeController();
        controller.processUnsubscribe();
        Test.stopTest();

        System.assertNotEquals(ApexPages.getMessages().size(), 0, 'Error message should be added if no email is found');
    }

    @isTest
    static void testProcessUnsubscribeWhenAlreadyUnsubscribed() {
        Contact testContact = [SELECT Id, Email FROM Contact LIMIT 1];
        Email_Subscription__c testSubscription = [SELECT Id FROM Email_Subscription__c WHERE Email__c = :testContact.Email LIMIT 1];
        testSubscription.Survey_Opt_out__c = true;
        update testSubscription;

        Test.startTest();
        ApexPages.currentPage().getParameters().put('contactId', testContact.Id);
        UnsubscribeController controller = new UnsubscribeController();
        controller.processUnsubscribe();
        Test.stopTest();

        System.assertNotEquals(ApexPages.getMessages().size(), 0, 'Error message should be added if already unsubscribed');
    }

    @isTest
    static void testProcessUnsubscribeWithoutOptOutChecked() {
        Contact testContact = [SELECT Id, Email FROM Contact LIMIT 1];

        Test.startTest();
        ApexPages.currentPage().getParameters().put('contactId', testContact.Id);
        UnsubscribeController controller = new UnsubscribeController();
        controller.optOut = false;  // User did not check the box
        controller.processUnsubscribe();
        Test.stopTest();

        System.assertNotEquals(ApexPages.getMessages().size(), 0, 'Error message should be added if opt-out is not checked');
    }

    @isTest
    static void testProcessUnsubscribeWithQueryException() {
        // Insert a contact without an Email_Subscription__c record
        Contact testContact = new Contact(FirstName = 'QueryEx', LastName = 'User', Email = 'queryex@example.com');
        insert testContact;

        Test.startTest();
        ApexPages.currentPage().getParameters().put('contactId', testContact.Id);
        UnsubscribeController controller = new UnsubscribeController();
        controller.optOut = true;
        controller.processUnsubscribe();
        Test.stopTest();

        Email_Subscription__c newSubscription = [SELECT Survey_Opt_out__c FROM Email_Subscription__c WHERE Email__c = :testContact.Email LIMIT 1];
        System.assertEquals(newSubscription.Survey_Opt_out__c, true, 'New subscription should be inserted when QueryException is caught');
    }
}