public class UpdateDataCategoryfromKnowledgeScheduler implements schedulable {
    
    public void execute(SchedulableContext sc) {
        // Instantiate the batch class and execute it
        DateTime lastModifiedDateToGetArtical = Date.today() -1;
        String query = 'SELECT Id,KnowledgeArticleId FROM Knowledge__kav WHERE PublishStatus = \'online\' and LastModifiedDate >= '+lastModifiedDateToGetArtical.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
        UpdateDataCategoryfromKnowledgeBatch batch = new UpdateDataCategoryfromKnowledgeBatch(query);
        Database.executeBatch(batch);
    }
}