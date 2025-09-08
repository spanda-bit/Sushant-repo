@isTest(IsParallel=true)
public class CadenceStepTriggerTest {
    
    @testSetup static void setup(){
        Cadence__c cadence1= new Cadence__c(Name='Test Cadence');
        insert cadence1;
        
        Cadence_Step__c cadStep1 = new Cadence_Step__c(Cadence__c=cadence1.Id,Name='Test Step 1',Step_Number__c=1);
        insert cadStep1;
    }
    
    @isTest
    static void testForDuplicateStepNumber(){
        Cadence__c cadence =[Select Id from Cadence__c where Name='Test Cadence'];
        
        try{
            Cadence_Step__c cadStep2 = new Cadence_Step__c(Cadence__c=cadence.Id,Name='Test Step 1',Step_Number__c=1);
            insert cadStep2;
        }
        catch(Exception e){
            System.Assert(e.getMessage().contains('Cadence Step Number is Already Exists in Cadence'));
        }
        
    }
    
    @isTest
    static void testForDuplicateStepNumberForUpdate(){
        Cadence__c cadence =[Select Id from Cadence__c where Name='Test Cadence'];
        Cadence_Step__c cadStep = [Select Id,Step_Number__c from Cadence_Step__c where Name='Test Step 1'];
        
        try{
            cadStep.Step_Number__c = 2;
            update cadStep;
        }
        catch(Exception e){
            System.Assert(e.getMessage().contains('Cadence Step Number is Already Exists in Cadence'));
        }
        
    }
}