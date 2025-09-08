/*
Ticket No.: EIA-4369
Discription: Update 'Data Category Selection Tree' field when knowledge Artical is published
*/
public class UpdateDataCategoryfromKnowledgeBatch implements Database.Batchable<sObject> {
    
    private String query;
    
    public UpdateDataCategoryfromKnowledgeBatch(String query) {
        this.query = query;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {       
       return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<Knowledge__kav> scope){
        // process each batch of records and upsert Data Category Selection Tree records
        try {
            Map<Id,Knowledge__kav> mapOfArticleIdAndKnowledge = new Map<Id,Knowledge__kav>();
            List<Knowledge__DataCategorySelection> dataCategories = new List<Knowledge__DataCategorySelection>();
            Map<Id,String> mapOfArticleIdAndDataCategoreTree = new Map<Id,String>(); 
            for(Knowledge__kav knowledge : scope){
                mapOfArticleIdAndKnowledge.put(knowledge.Id,knowledge);
            }
            if(!mapOfArticleIdAndKnowledge.isEmpty()){
                dataCategories = findDataCategoriesByArticleId(mapOfArticleIdAndKnowledge.keySet());
            }
            
            if(!dataCategories.isEmpty()){
                DataCategoryDAO dataCategoryDAO = new DataCategoryDAO();            
                for(Knowledge__DataCategorySelection dataCategorie : dataCategories){
                    String dataCategoreTreeVal;
                    CategoryService.Categorization categorization = dataCategoryDAO.getCategorization(dataCategorie);
                    if(categorization.categoryLabel != null){
                        dataCategoreTreeVal = dataCategorie.DataCategoryGroupName + ' > ' + categorization.categoryLabel;
                        if(categorization.sectionLabel != null){
                            dataCategoreTreeVal = dataCategoreTreeVal + ' > ' + categorization.sectionLabel;
                        }
                        if(categorization.subSectionLabel != null){
                            dataCategoreTreeVal = dataCategoreTreeVal + ' > ' + categorization.subSectionLabel;
                        }
                    }else{
                        dataCategoreTreeVal = dataCategorie.DataCategoryGroupName + ' > ' + dataCategorie.DataCategoryName;
                    }
                    mapOfArticleIdAndDataCategoreTree.put(dataCategorie.ParentId,dataCategoreTreeVal);
                }   
            }
            
            if(!mapOfArticleIdAndDataCategoreTree.isEmpty()){
                List<Data_Category_Selection_Tree__c> upsertdataCategoryTree = new List<Data_Category_Selection_Tree__c>();
                Map<Id,Data_Category_Selection_Tree__c> mapOfArticleIdAndExstingdatCatSectionTree = new Map<Id,Data_Category_Selection_Tree__c>();
                Set<Id> setOfKnowledgeArticleId = new Set<Id>();
                for(String articleId : mapOfArticleIdAndDataCategoreTree.keySet()){
                    setOfKnowledgeArticleId.add(mapOfArticleIdAndKnowledge.get(articleId).KnowledgeArticleId);
                }
                
                for(Data_Category_Selection_Tree__c datCatSectionTree  : [SELECT Id,Article__c,ArticleDataCategoryPath__c,KnowledgeArticleId__c,Article_Version_Id__c 
                                                                          FROM Data_Category_Selection_Tree__c
                                                                          WHERE KnowledgeArticleId__c IN : setOfKnowledgeArticleId])
                {
                    mapOfArticleIdAndExstingdatCatSectionTree.put(datCatSectionTree.KnowledgeArticleId__c,datCatSectionTree);
                }
                for(Id articleId : mapOfArticleIdAndDataCategoreTree.keySet()){
                    String KnowledgeArticleId = mapOfArticleIdAndKnowledge.get(articleId).KnowledgeArticleId;
                    Data_Category_Selection_Tree__c dataCategory = new Data_Category_Selection_Tree__c();
                    if(!mapOfArticleIdAndExstingdatCatSectionTree.isEmpty() && mapOfArticleIdAndExstingdatCatSectionTree.size() > 0){
                        if(mapOfArticleIdAndExstingdatCatSectionTree.containsKey(KnowledgeArticleId)){
                            dataCategory.Id = mapOfArticleIdAndExstingdatCatSectionTree.get(KnowledgeArticleId).Id;
                        }
                    }
                    dataCategory.Article__c = articleId;
                    dataCategory.ArticleDataCategoryPath__c = mapOfArticleIdAndDataCategoreTree.get(articleId);
                    dataCategory.KnowledgeArticleId__c = KnowledgeArticleId;
                    dataCategory.Article_Version_Id__c = articleId;
                    upsertdataCategoryTree.add(dataCategory);
                }
                if (!upsertdataCategoryTree.isEmpty()) {        
                    // upsert Data Category Selection Tree records
                    Database.UpsertResult[] results = Database.upsert(upsertdataCategoryTree, true);
                }
            }
        }catch (Exception e) {
            System.debug('An error occurred: '+e.getMessage()+'\n'+ e.getStackTraceString());
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        
    }
    
    private List<Knowledge__DataCategorySelection> findDataCategoriesByArticleId(Set<Id> articleIds){        
        List<Knowledge__DataCategorySelection> dataCategories = new List<Knowledge__DataCategorySelection>();
        if(!articleIds.isEmpty()){
            dataCategories = [SELECT ParentId, DataCategoryGroupName, DataCategoryName
                              FROM Knowledge__DataCategorySelection
                              WHERE ParentId IN : articleIds];
            return (!dataCategories.isEmpty() ? dataCategories : null);
        }
        return null;
    }
}