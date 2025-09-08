@isTest(IsParallel=true)
public class PlaybookFieldUpdatesTest {
    
    @TestSetUp
    static void setUp(){
        Country__c country = TestDataFactory.createCountry(True);
    }
    
	@isTest
    static void testPlaybookFieldUpdate(){
        String currencyIsoCode = 'USD';
        
        Account acc = new Account(Name='Test account', GPP_Last_Sent_Date__c = Date.today());
        acc.BillingCity = 'New York';
        acc.BillingCountry = 'United States';
        acc.BillingState = 'New York';
        acc.BillingStreet = 'abc 1234';
        insert acc;
            
        Cadence__c cadence1= new Cadence__c(Name='Test Cadence');
        insert cadence1;
        
        Cadence_Step__c cadStep1 = new Cadence_Step__c(Cadence__c=cadence1.Id,
                                                       Name='Test Step 1',
                                                       Step_Number__c=1,
                                                       step_type__c ='Task',
                                                       subject__c='test',
                                                       Step_Description__c ='a Description'
                                                       
                                                      );
        insert cadStep1;
        
        Cadence_member__c cadMen = new Cadence_Member__c(
            Account__c = acc.id,
            cadence__c = cadence1.id
            
            );
        
        Account_field_Update__c afu = new Account_field_update__c(
        	field_name__c='Name',
            field_value__c ='testtest',
            playbook_step__c =cadstep1.id
            
        );
        insert afu;
        insert cadMen;
        
        playbookFieldUpdates.inputVariable invar = new playbookFieldUpdates.inputVariable();
        invar.AccountId=acc.id;
        invar.stepId=cadstep1.id;
        playbookFieldUpdates.runFieldUpdates(new list<playbookFieldUpdates.inputVariable>{invar});
        
        
    }
}