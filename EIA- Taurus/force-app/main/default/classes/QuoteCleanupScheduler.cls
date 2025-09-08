global class QuoteCleanupScheduler implements Schedulable{
  
    global void execute(SchedulableContext SC){

        QuoteCleanupBatch bc = new QuoteCleanupBatch();
        Database.executeBatch(bc,200);
    }
  
}