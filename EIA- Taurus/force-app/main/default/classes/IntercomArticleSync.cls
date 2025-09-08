public with sharing class IntercomArticleSync extends IntercomSync {
    @testVisible
    private IntercomCollectionService intercomCollectionService;
    
    @testVisible
    private IntercomSectionService intercomSectionService;
    
    @testVisible
    private IntercomArticleService intercomArticleService;
    
    @testVisible
    private IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
    
    public IntercomArticleSync() {
    }
    
    public IntercomArticleSync(
        IntercomCollectionService intercomCollectionService,
        IntercomSectionService intercomSectionService,
        IntercomArticleService intercomArticleService
    ) {
        this.intercomCollectionService = intercomCollectionService;
        this.intercomSectionService = intercomSectionService;
        this.intercomArticleService = intercomArticleService;
    }
    
    @testVisible
    public List<SideEffect> syncArticle(
        Id articleVersionId,
        Knowledge__kav articleVersion,
        List<SalesForceService.Categorization> articleCategorizations
    ) {
        List<SideEffect> dmlSideEffects = new List<SideEffect>();
        
        try { 
            if (articleCategorizations.size() == 0) {
                throw new GPUserException(GPUserException.SYNC_NO_EXTERNAL_CATEGORY);
            }
            
            // Get all intercom collections
            List<IntercomCollection> intercomCollections = intercomCollectionService.getCollections();
            
            // Get current intercom sections
            //List<IntercomSection> intercomSections = intercomSectionService.getSections();
            
            // Initial state for all versions of this article in all sections where isSynced = true and isArchived = false. Note: potential pending transactions
            List<IntercomArticleSyncData__c> articleSyncDataList = intercomSyncDataService.getSyncedArticles(
                articleVersion.KnowledgeArticleId
            );
            
            for (
                SalesForceService.Categorization categorization : articleCategorizations
            ) {
                logHelperInstance.addLog(
                    'IntercomArticleSync',
                    'syncArticle',
                    'Category: ' +
                    categorization.categoryLabel +
                    ' Section: ' +
                    categorization.sectionLabel
                );
                String intercomSectionId = resolveIntercomSectionId(
                    categorization.categoryLabel,
                    categorization.sectionLabel,
                    categorization.subSectionLabel,
                    intercomCollections
                );
                if (intercomSectionId == null) {
                    throw new GPSystemException(
                        GPSystemException.INTERCOM_RESOLVE_SECTION_FAIL +
                        ' ' +
                        categorization.categoryLabel +
                        ':' +
                        categorization.sectionLabel
                    );
                }
                // State for this Intercom Section -> Article (synced and not archived)
                IntercomArticleSyncData__c articleSyncData = intercomSyncDataService.findBySectionId(
                    articleSyncDataList,
                    intercomSectionId
                );

                if (articleSyncData != null) {
                    articleSyncDataList = intercomSyncDataService.removeFromList(
                        articleSyncDataList,
                        articleSyncData
                    );
                    
                    // update the article using state articleId: intercom api
                    IntercomArticle article = intercomArticleService.updateArticle(
                        articleVersion,
                        articleSyncData.IntercomArticleId__c
                    );
                    
                    if (article != null) {
                        if (articleSyncData.ArticleVersionId__c == articleVersion.Id) {
                            // update state
                            articleSyncData.LastSync__C = Datetime.now();
                            dmlSideEffects.add(
                                sideEffectFactory.getSideEffect(
                                    Enums.SideEffectType.INTERCOM_STATE_ARTICLE_UPDATE,
                                    articleSyncData
                                )
                            );
                        } else {
                            // update state
                            articleSyncData.IsSynced__c = false;
                            articleSyncData.LastSync__C = Datetime.now();
                            dmlSideEffects.add(
                                sideEffectFactory.getSideEffect(
                                    Enums.SideEffectType.INTERCOM_STATE_ARTICLE_UPDATE,
                                    articleSyncData
                                )
                            );
                            
                            // create new state
                            IntercomArticleSyncData__c insertSyncData = intercomSyncDataService.createSyncDataSuccess(
                                articleVersion,
                                intercomSectionId,
                                article.id
                            );
                            dmlSideEffects.add(
                                sideEffectFactory.getSideEffect(
                                    Enums.SideEffectType.INTERCOM_STATE_ARTICLE_INSERT,
                                    insertSyncData
                                )
                            );
                        }
                    }
                } else {
                    // create the article
                    IntercomArticle article = intercomArticleService.createArticle(
                        articleVersion,
                        intercomSectionId
                    );
                    
                    // create new state
                    if (article != null) {
                        IntercomArticleSyncData__c insertSyncData = intercomSyncDataService.createSyncDataSuccess(
                            articleVersion,
                            intercomSectionId,
                            article.id
                        );
                        dmlSideEffects.add(
                            sideEffectFactory.getSideEffect(
                                Enums.SideEffectType.INTERCOM_STATE_ARTICLE_INSERT,
                                insertSyncData
                            )
                        );
                    }
                }
            }
            
            dmlSideEffects.addAll(
                handleUncategorizedArticles(articleSyncDataList, intercomCollections)
            );
            
            return dmlSideEffects;
        } catch (Exception e) {
            String message = '';
            String exceptionMessage = null;
            
            if (e instanceof GPUserException) {
                message = e.getMessage();
            } else {
                message = CustomMessages.GENERIC_SYNC_FAIL;
                exceptionMessage = e.getMessage();
            }
            
            intercomSyncDataService.insertArticleSyncDataException(
                articleVersion,
                message,
                exceptionMessage
            );
            
            eventHelper.finishSyncEvent(
                articleVersionId,
                null,
                Enums.FinishEventType.ABORT,
                Enums.EventSource.INTERCOM.name()
            );
            
            return dmlSideEffects;
        }
    }
    
    // Handle when an article is assosciated with multiple sections and has one of those sections removed (section not deleted)
    private List<SideEffect> handleUncategorizedArticles(
        List<IntercomArticleSyncData__c> articleSyncDataList,
        List<IntercomCollection> intercomSections
    ) {
        List<SideEffect> dmlSideEffects = new List<SideEffect>();
        
        for (IntercomArticleSyncData__c articleSyncDataItem : articleSyncDataList) {
            logHelperInstance.addLog(
                'IntercomArticleSync',
                'handleUncategorizedArticles',
                'Section: ' +
                articleSyncDataItem.IntercomSectionId__c +
                ' Article: ' +
                articleSyncDataItem.IntercomArticleId__c
            );
            
            if (
                IntercomSectionService.sectionExistsInIntercom(
                    intercomSections,
                    articleSyncDataItem.IntercomSectionId__c
                )
            ) {
                // Delete article
                Boolean articleDeleted = intercomArticleService.archiveArticle(
                    articleSyncDataItem.IntercomArticleId__c
                )
                    .deleted;
                
                // Update state
                if (articleDeleted) {
                    articleSyncDataItem.IsSynced__c = false;
                    articleSyncDataItem.IntercomArchived__c = true;
                    articleSyncDataItem.LastSync__C = Datetime.now();
                    dmlSideEffects.add(
                        sideEffectFactory.getSideEffect(
                            Enums.SideEffectType.INTERCOM_STATE_ARTICLE_UPDATE,
                            articleSyncDataItem
                        )
                    );
                }
            }
        }
        return dmlSideEffects;
    }
}