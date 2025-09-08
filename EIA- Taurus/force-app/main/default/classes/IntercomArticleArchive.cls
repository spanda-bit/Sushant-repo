public with sharing class IntercomArticleArchive extends IntercomSync {
    @testVisible
    private IntercomCollectionService intercomCollectionService;
    
    @testVisible
    private IntercomSectionService intercomSectionService;
    
    @testVisible
    private IntercomArticleService intercomArticleService;
    
    @testVisible
    private IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
    
    public IntercomArticleArchive() {
    }
    
    public IntercomArticleArchive(
        IntercomCollectionService intercomCollectionService,
        IntercomSectionService intercomSectionService,
        IntercomArticleService intercomArticleService
    ) {
        this.intercomCollectionService = intercomCollectionService;
        this.intercomSectionService = intercomSectionService;
        this.intercomArticleService = intercomArticleService;
    }
    
    @testVisible
    public class ArchiveResponse {
        public String message;
        public List<SideEffect> sideEffects;
        
        public ArchiveResponse() {
            message = '';
            sideEffects = new List<SideEffect>();
        }
    }
    
    @testVisible
    public ArchiveResponse archiveArticle(
        Id articleVersionId,
        Knowledge__kav articleVersion,
        List<SalesForceService.Categorization> categorizations
    ) {
        String message = '';
        List<SideEffect> dmlSideEffects = new List<SideEffect>();
        ArchiveResponse archiveResponse = new ArchiveResponse();
        
        try {
            // Get all intercom collections
            List<IntercomCollection> intercomCollections = intercomCollectionService.getCollections();
            
            // Get current intercom sections
            //List<IntercomSection> intercomSections = intercomSectionService.getSections();
            
            // State for all versions of this article in all sections where isSynced = true and isArchived = false
            List<IntercomArticleSyncData__c> articleSyncDataList = intercomSyncDataService.getSyncedArticles(
                articleVersion.KnowledgeArticleId
            );
            Boolean isSynced = intercomSyncDataService.isArticleVersionSynced(
                articleVersionId
            );
            
            if (!isSynced) {
                throw new GPUserException(GPUserException.ARCHIVE_UNSYNCED_VERSION);
            }
            
            for (SalesForceService.Categorization categorization : categorizations) {
                logHelperInstance.addLog(
                    'IntercomArticleArchive',
                    'archiveArticle',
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
                    // archive the article using state articleId: intercom api
                    Boolean deleted = intercomArticleService.archiveArticle(
                        articleSyncData.IntercomArticleId__c
                    )
                        .deleted;
                    
                    if (deleted) {
                        // update state
                        articleSyncData.IntercomArchived__c = true;
                        articleSyncData.LastSync__C = Datetime.now();
                        dmlSideEffects.add(
                            sideEffectFactory.getSideEffect(
                                Enums.SideEffectType.INTERCOM_STATE_ARTICLE_UPDATE,
                                articleSyncData
                            )
                        );
                    }
                }
            }
            
            archiveResponse.sideEffects = dmlSideEffects;
            return archiveResponse;
        } catch (Exception e) {
            logHelperInstance.addLog(
                'IntercomIntegrationService',
                'archiveArticle',
                'Exception ' + e.getMessage()
            );
            
            if (e instanceof GPUserException) {
                message = e.getMessage();
            } else {
                message = CustomMessages.GENERIC_ARCHIVE_FAIL;
            }
            
            archiveResponse.sideEffects = dmlSideEffects;
            archiveResponse.message = message;
            return archiveResponse;
        }
    }
}