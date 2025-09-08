global class GP_CustomerSegmentationScheduler implements Schedulable {
	global void execute(SchedulableContext SC) {
      GP_CustomerSegmentationBatch csBatch = new GP_CustomerSegmentationBatch(); 
      Database.executeBatch(csBatch,20);
   }
}