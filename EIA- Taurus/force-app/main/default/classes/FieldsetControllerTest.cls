/**
 * @author       Tiaan Swart (tswart@deloitte.co.nz)
 * @date         2019-05-18
 * @description  FieldsetControllerTest
 * 
 * CHANGE LOG
 * 2019-05-18 - Initial Setup of FieldsetControllerTest
 * Modified by: Ramiro Torres @ Globalization Partners.
 **/
@IsTest(IsParallel=true)
private class FieldsetControllerTest {

    @IsTest
    static void testMetadata() {
        Country__c country = TestDataFactory.createCountry(True);
        Account testAccount = new Account(Name = 'Da Test Company');
        testAccount.BillingCountry = 'United States';
        testAccount.CurrencyIsoCode = 'USD';
        testAccount.BillingCity = 'Boston';
        testAccount.BillingState = 'New York';
        testAccount.BillingStreet = 'Broadway 12  Calle Walaby';
        testAccount.Account_Type_Defined__c = 'PUBLIC';
        testAccount.Website = 'www.google.com';
        testAccount.Industry = 'Transportation ';
        testAccount.Top_Level_Industry__c = testAccount.Industry;
        testAccount.Type='Partner';
        testAccount.Is_GP_Recruit_Customer__c = false;
        insert testAccount;

        Contact testContact = new Contact(FirstName='Test', LastName='Name', AccountId=testAccount.Id);
        insert testContact;

        

        FieldsetController.MetadataResponse resp = FieldsetController.getObjectMetadata(testAccount.Id);
        System.assertEquals('Account', resp.sObjectName, 'Expected the correct SObject Type to be returned');

        resp = FieldsetController.getObjectMetadata(testContact.Id);
        System.assertEquals('Contact', resp.sObjectName, 'Expected the correct SObject Type to be returned');
        
        /*
        resp = FieldsetController.getFieldSetMetadata(testAccount.Id, 'CX_Field_Set');
        System.assertEquals('Account', resp.sObjectName, 'Expected the correct SObject Type to be returned');
        System.assertNotEquals(null, resp.fieldSetLabel, 'Expected to have a field set name');
        System.assertNotEquals(true, resp.fieldsMetadata.isEmpty(), 'Expected to have fields for the field set');

        resp = FieldsetController.getFieldSetMetadata(testContact.Id, 'Name');
        System.assertEquals('Contact', resp.sObjectName, 'Expected the correct SObject Type to be returned');
        System.assertNotEquals(null, resp.fieldSetLabel, 'Expected to have a field set name');
        System.assertNotEquals(true, resp.fieldsMetadata.isEmpty(), 'Expected to have fields for the field set');*/

        try {
            resp = FieldsetController.getFieldSetMetadata(null, null);
            System.assertEquals(true, false, 'Expected the test not to continue');
        } catch (AuraHandledException ex) {
            System.assertEquals(true, true, 'Expected the test to encounter an AuraHandledException');
        }

        try {
            resp = FieldsetController.getFieldSetMetadata(testAccount.Id, null);
            System.assertEquals(true, false, 'Expected the test not to continue');
        } catch (AuraHandledException ex) {
            System.assertEquals(true, true, 'Expected the test to encounter an AuraHandledException');
        }

        try {
            resp = FieldsetController.getFieldSetMetadata(testAccount.Id, 'FakeFieldSetNameForTest');
            System.assertEquals(true, false, 'Expected the test not to continue');
        } catch (AuraHandledException ex) {
            System.assertEquals(true, true, 'Expected the test to encounter an AuraHandledException');
        }

    }

}