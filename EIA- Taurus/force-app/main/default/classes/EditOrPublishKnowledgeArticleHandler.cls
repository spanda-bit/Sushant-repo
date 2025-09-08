public with sharing class EditOrPublishKnowledgeArticleHandler {
    public static void editPublishedArticle(List<String> articleNumber){
        Id batchId = Database.executeBatch(new EditPublishedKnowledgeArticle(articleNumber), 5);
        System.debug('Batch Id: '+batchId);
    }
    public static void publishArticle(List<String> articleNumber){
        Id batchId = Database.executeBatch(new PublishKnowledgeArticles(articleNumber), 10);
        System.debug('Batch Id: '+batchId);
    }
}