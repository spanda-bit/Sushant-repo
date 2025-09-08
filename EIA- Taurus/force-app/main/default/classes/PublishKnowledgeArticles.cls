public with sharing class PublishKnowledgeArticles implements Database.Batchable<sObject> {
    
    List<String> articleNumber;

    public PublishKnowledgeArticles(List<String> articleNumber) {
        this.articleNumber = articleNumber;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, KnowledgeArticleId, ArticleNumber FROM Knowledge__kav WHERE ArticleNumber IN:articleNumber'+(Test.isRunningTest() ?' LIMIT 10' : '');//Please change LIMIT as per the class who is calling this class.
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Knowledge__kav> articles){
        // process each batch of records
        for (Knowledge__kav article : articles) {
            try{
                KbManagement.PublishingService.publishArticle(article.KnowledgeArticleId, true);
                System.debug(' KnowledgeArticleId: '+article.KnowledgeArticleId+' ArticleNumber: '+article.ArticleNumber);
            }catch(Exception e){
                System.debug('Issue occured Id: '+article.id+' '+e);
            }
        }
    }

    public void finish(Database.BatchableContext bc){}
}