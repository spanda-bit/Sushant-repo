@isTest(IsParallel=true)
public class pricingTierTriggerTest {
  @isTest
  static void executeTrigger() {
        Pricing_Tier__c pt = new Pricing_Tier__c(Activated__c = true, First__c  = true, Tier_number__c = 2);
      	System.Test.startTest();
      	insert pt;
      	System.Test.stopTest();

      	system.assertnotequals(pt, null);
  }

}