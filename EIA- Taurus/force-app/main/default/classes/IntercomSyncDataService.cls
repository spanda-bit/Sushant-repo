public with sharing class IntercomSyncDataService {
    @testVisible
    private IntercomArticleSyncDataDAO articleSyncDataDAO = new IntercomArticleSyncDataDAO();
    
    @testVisible
    private ArticleVersionDAO articleVersionDAO = new ArticleVersionDAO();
    
    @testVisible
    private IntercomSectionMappingDAO intercomSectionMappingDAO = new IntercomSectionMappingDAO();
    
    @testVisible
    private SalesForceService salesforceService = new SalesForceService();
    
    @testVisible
    private LogHelper logHelperInstance = new LogHelper();
    
    public IntercomSyncDataService() {
    }
    
    public List<IntercomArticleSyncData__c> findSyncData(
        String articleVersionId
    ) {
        return articleSyncDataDAO.findSyncData(articleVersionId);
    }
    
    public List<IntercomArticleSyncData__c> findSyncDataBySection(
        String sectionId
    ) {
        return articleSyncDataDAO.findSyncDataBySection(sectionId);
    }
    
    public List<IntercomArticleSyncData__c> getSyncedArticles(
        String knowledgeArticleId
    ) {
        return articleSyncDataDAO.getSyncedArticles(knowledgeArticleId);
    }
    
    public Knowledge__kav getSyncedVersionForArticle(String knowledgeArticleId) {
        List<IntercomArticleSyncData__c> syncedArticles = articleSyncDataDAO.getSyncedArticles(
            knowledgeArticleId
        );
        
        if (syncedArticles.size() != 0) {
            Knowledge__kav version = articleVersionDAO.findArticleVersionById(
                syncedArticles[0].ArticleVersionId__c
            );
            
            return version;
        }
        
        return null;
    }
    
    public Boolean checkArticleCategories(Knowledge__kav articleVersion) {
        logHelperInstance.addLog(
            'IntercomSyncDataService',
            'checkArticleCategories',
            'Check Started. Article version ID: ' + articleVersion.Id
        );
        
        try {
            List<IntercomArticleSyncData__c> syncedArticles = articleSyncDataDAO.getSyncedArticles(
                articleVersion.KnowledgeArticleId
            );
            
            List<SalesForceService.Categorization> categorizations = salesforceService.getArticleCategories(
                articleVersion.Id
            );
            
            if (categorizations.size() == 0) {
                return false;
            }
            
            // map article's sectionId and articleId from Intercom
            Map<String, String> intercomIds = new Map<String, String>();
            
            for (IntercomArticleSyncData__c syncedArticle : syncedArticles) {
                if (syncedArticle.IntercomArticleId__c != null && syncedArticle.IntercomArticleId__c != '0') {
                    intercomIds.put(
                        syncedArticle.IntercomSectionId__c,
                        syncedArticle.IntercomArticleId__c
                    );
                }
            }
            Map<String, IntercomSectionMapping__c> mapOfSectionNameAndSectionMapingRec = getIntercomSectionMappingsByName();
            Map<String, IntercomSectionMapping__c> mapOfSubSectionNameAndSectionMapingRec = getIntercomSubSectionMappingsByName();
            for (SalesForceService.Categorization categorization : categorizations) {
                
                IntercomSectionMapping__c sectionMapping = mapOfSectionNameAndSectionMapingRec.containsKey(categorization.sectionName) 
                                                             ? mapOfSectionNameAndSectionMapingRec.get(categorization.sectionName) : null;
               if(categorization.subSectionName != null){
                    sectionMapping = mapOfSubSectionNameAndSectionMapingRec.containsKey(categorization.subSectionName) 
                        ? mapOfSubSectionNameAndSectionMapingRec.get(categorization.subSectionName) : null;
                }
                
                if (sectionMapping == null) {
                    // No Intercom section mapping was found for this Data Category
                    return false;
                }                
                 system.debug('-intercomIds-'+intercomIds);
                String sectionId = sectionMapping.IntercomSectionId__c;
                String subSectionId = sectionMapping.IntercomSubSectionId__c;
                if (!intercomIds.containskey(sectionId) && subSectionId == null) {
                    // Section exists on Intercom but the article isn't synced to that section
                    return false;
                }                
                else if (!intercomIds.containskey(subSectionId) && subSectionId != null) {
                    // Sub Section exists on Intercom but the article isn't synced to that section
                    return false;
                }
                
                if (categorization.categoryName != sectionMapping.CategoryName__c) {
                    return false;
                }
                intercomIds.remove(sectionId);
                intercomIds.remove(subSectionId);
            }
            
            if (intercomIds.size() > 0) {
                // Some sections are not present anymore on Salesforce
                return false;
            }
            
            return true;
        } catch (Exception e) {
            logHelperInstance.addLog(
                'IntercomSyncDataService',
                'checkArticleCategories',
                'Exception' + e.getMessage()
            );
            
            throw e;
        }
    }
    
    public Map<String, IntercomSectionMapping__c> getIntercomSectionMappingsByName() {
        Map<String, IntercomSectionMapping__c> sectionMap = new Map<String, IntercomSectionMapping__c>();
        List<IntercomSectionMapping__c> listIntercomSectionMappingRec = [SELECT Id, SectionName__c, IntercomSectionId__c, SectionLabel__c, CategoryName__c, 
                                                                         IntercomCollectionId__c, SubSectionLabel__c, SubSectionName__c, IntercomSubSectionId__c 
                                                                         FROM IntercomSectionMapping__c  WHERE SectionName__c != null AND SubSectionName__c = null];
        if(!listIntercomSectionMappingRec.isEmpty()){
            for (IntercomSectionMapping__c mapping : listIntercomSectionMappingRec) {
                if(!sectionMap.containsKey(mapping.SubSectionName__c)){
                    sectionMap.put(mapping.SectionName__c, mapping);
                }
            }
        }
        return sectionMap;
    }
    
    public Map<String, IntercomSectionMapping__c> getIntercomSubSectionMappingsByName() {
        Map<String, IntercomSectionMapping__c> subSectionMap = new Map<String, IntercomSectionMapping__c>();
        List<IntercomSectionMapping__c> listIntercomSectionMappingRec = [SELECT Id, SectionName__c, IntercomSectionId__c, SectionLabel__c, CategoryName__c, 
                                                                         IntercomCollectionId__c, SubSectionLabel__c, SubSectionName__c, IntercomSubSectionId__c
                                                                         FROM IntercomSectionMapping__c  WHERE SubSectionName__c != null];
        if(!listIntercomSectionMappingRec.isEmpty()){
            for (IntercomSectionMapping__c mapping : listIntercomSectionMappingRec) {
                if(!subSectionMap.containsKey(mapping.SubSectionName__c)){
                    subSectionMap.put(mapping.SubSectionName__c, mapping);
                }
            }
        }
        return subSectionMap;
    }  
    
    public IntercomArticleSyncData__c createSyncDataSuccess(
        Knowledge__kav articleVersion,
        String sectionId,
        String articleId
    ) {
        IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
        articleSyncData.KnowledgeArticleId__c = articleVersion.KnowledgeArticleId;
        articleSyncData.ArticleVersionId__c = articleVersion.Id;
        articleSyncData.IntercomSectionId__c = sectionId;
        articleSyncData.IntercomArticleId__c = articleId;
        articleSyncData.LastSync__c = Datetime.now();
        articleSyncData.IntercomSyncStatus__c = Enums.SyncStatus.SUCCESS.ordinal();
        articleSyncData.StatusMessage__c = '';
        articleSyncData.isSynced__c = true;
        return articleSyncData;
    }
    
    public List<IntercomArticleSyncData__c> removeFromList(
        List<IntercomArticleSyncData__c> articleSyncDataList,
        IntercomArticleSyncData__c articleSyncData
    ) {
        Integer idx = articleSyncDataList.indexOf(articleSyncData);
        if (idx == -1) {
            return articleSyncDataList;
        }
        List<IntercomArticleSyncData__c> clonedList = articleSyncDataList.clone();
        clonedList.remove(idx);
        
        return clonedList;
    }
    
    public IntercomArticleSyncData__c findBySectionId(
        List<IntercomArticleSyncData__c> syncDataList,
        String sectionId
    ) {
        for (IntercomArticleSyncData__c syncData : syncDataList) {
            if (syncData.IntercomSectionId__c == sectionId) {
                return syncData;
            }
        }
        return null;
    }
    
    public Boolean isArticleVersionSynced(String articleVersionId) {
        List<IntercomArticleSyncData__c> articleSyncDataList = findSyncData(
            articleVersionId
        );
        Boolean isSynced = true;
        if (articleSyncDataList == null || articleSyncDataList.isEmpty()) {
            isSynced = false;
        } else {
            for (IntercomArticleSyncData__c articleSyncData : articleSyncDataList) {
                if (!articleSyncData.IsSynced__c) {
                    isSynced = false;
                    break;
                }
            }
        }
        return isSynced;
    }
    
    public void insertArticleSyncDataException(
        Knowledge__kav articleVersion,
        String message,
        String exceptionMessage
    ) {
        
        // create new ArticleSyncData with exception message
        IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
        articleSyncData.KnowledgeArticleId__c = articleVersion.KnowledgeArticleId;
        articleSyncData.ArticleVersionId__c = articleVersion.Id;
        articleSyncData.IntercomSectionId__c = '0';
        articleSyncData.IntercomArticleId__c = '0';
        articleSyncData.StatusMessage__c = message;
        articleSyncData.IntercomSyncStatus__c = Enums.SyncStatus.ERROR.ordinal();
        articleSyncDataDAO.insertSyncData(articleSyncData);
        
        String logMessage = (exceptionMessage != null)
            ? message + ' Exception: ' + exceptionMessage
            : message;
        logHelperInstance.addLog(
            'IntercomSyncDataService',
            'insertArticleSyncDataException',
            logMessage
        );
    }
}