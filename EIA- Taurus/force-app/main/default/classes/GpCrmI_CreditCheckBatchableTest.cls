@isTest(IsParallel=false) 
public class GpCrmI_CreditCheckBatchableTest {
    @testSetup
    static void setup(){
        Country__c country = TestDataFactory.createCountryByCurrencyIsoCode('Brazil', 'USD');
        
        List<Opportunity> oppList = new List<Opportunity>();
        
        //Insert an Account
        Account acc = new Account();
        acc.Name = 'Testing Account';
        acc.BillingCountry = 'Brazil';
        acc.BillingCity = 'João Pessoa';
        acc.BillingStreet = 'Av Epitácio Pessoa';
        acc.BillingState = 'Paraíba';
        acc.Top_Level_Industry__c = 'Education';
        insert acc;
        
        for(Integer i = 0; i < 15; i++){
            Opportunity opp = new Opportunity();
            opp.Name = 'Testing Opp' + i;
            opp.AccountId = acc.Id;
            opp.DNBI__DnB_Status__c = 'Completed';
            opp.StageName = 'Discovery & Value Setting';
            opp.CloseDate = date.today();
            opp.Name = 'Testing Opp';
            opp.CurrencyIsoCode = 'USD';
            oppList.add(opp);
        }
        insert oppList;
    }
    
    @isTest
    public static void test(){
        List<Id> listIds = new List<Id>();
        for (Opportunity op : [SELECT Id FROM Opportunity]){
            listIds.add(op.Id);
        }
                   
        Test.startTest();
        
        GpCrmI_CreditCheckBatchable batch = new GpCrmI_CreditCheckBatchable(listIds);
		Id batchId = Database.executeBatch(batch);
        
        GpCrmI_CreditCheckBatchable.run(listIds);
        
        Test.stopTest();
    }
}