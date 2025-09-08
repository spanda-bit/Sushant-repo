public with sharing class EditPublishedKnowledgeArticle implements Database.Batchable<sObject> {
    
    List<String> articleProcessed = new List<String>();
    List<String> articleNumber;

    public EditPublishedKnowledgeArticle(List<String> articleNumber){
        this.articleNumber = articleNumber;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, KnowledgeArticleId, ArticleNumber FROM Knowledge__kav WHERE ArticleNumber IN:articleNumber'+(Test.isRunningTest() ?' LIMIT 5' : '');
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Knowledge__kav> articles){
        // process each batch of records
        for (Knowledge__kav article : articles) {
            try{
                String id = KbManagement.PublishingService.editOnlineArticle (''+article.KnowledgeArticleId, false);
                System.debug('Id: '+article.Id+' KnowledgeArticleId: '+article.KnowledgeArticleId+' ArticleNumber: '+article.ArticleNumber+' new Id: '+id);
                articleProcessed.add(article.KnowledgeArticleId);
            }catch(Exception e){
                System.debug('Issue occured Id: '+article.id+' '+e);
            }
        }
    }

    public void finish(Database.BatchableContext bc){
        for (String kbId : articleProcessed) {
            System.debug('Processed Id: '+kbId);
        }
    }

}