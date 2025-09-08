trigger TaskTrigger on Task (before insert) {
    for(Task t : Trigger.new){
        if(t.Description == null && (t.Primary_Reason__c == 'Professional Unhappy with G-P' || t.Primary_Reason__c == 'Professional Situation')){
            t.Description = 'Ask the customer the reason and if there is a Backfill/GP Recruit opportunity';
        }
    }
}