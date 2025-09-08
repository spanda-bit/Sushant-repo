public with sharing class IntercomIntegrationService implements KnowledgeBaseIntegration {
    @testVisible
    private IntercomCollectionService intercomCollectionService = new IntercomCollectionService();
    
    @testVisible
    private IntercomSectionService intercomSectionService = new IntercomSectionService();
    
    @testVisible
    private IntercomArticleService intercomArticleService = new IntercomArticleService();
    
    @testVisible
    private IntercomSectionSync intercomSectionSync;
    
    @testVisible
    private IntercomArticleSync intercomArticleSync;
    
    @testVisible
    private IntercomArticleArchive intercomArticleArchive;
    
    @testVisible
    private EventHelper eventHelper = new EventHelper();
    
    public IntercomIntegrationService() {
    }
    
    public void authenticate() {
        intercomCollectionService.authenticate();
        intercomSectionService.authenticate();
        intercomArticleService.authenticate();
        intercomSectionSync = new IntercomSectionSync(
            intercomCollectionService,
            intercomSectionService,
            intercomArticleService
        );
        intercomArticleSync = new intercomArticleSync(
            intercomCollectionService,
            intercomSectionService,
            intercomArticleService
        );
        intercomArticleArchive = new intercomArticleArchive(
            intercomCollectionService,
            intercomSectionService,
            intercomArticleService
        );
    }
    
    @testVisible
    public void syncArticle(
        Id articleVersionId,
        Knowledge__kav articleVersion,
        List<SalesForceService.Categorization> allCategorizations,
        List<SalesForceService.Categorization> articleCategorizations
    ) {
        List<SideEffect> dmlSideEffects = new List<SideEffect>();
        
        IntercomSectionSync.UpdateSectionsResponse response = intercomSectionSync.updateSections(
            allCategorizations,
            articleVersion
        );
        dmlSideEffects.addAll(response.sideEffects);
        
        if (response.success) {
            eventHelper.startSyncEvent(
                articleVersionId,
                0,
                Enums.EventSource.INTERCOM.name()
            );
            
            dmlSideEffects.addAll(
                intercomArticleSync.syncArticle(
                    articleVersionId,
                    articleVersion,
                    articleCategorizations
                )
            );
        }
        
        for (SideEffect sideEffect : dmlSideEffects) {
            sideEffect.operate();
        }
        
        eventHelper.finishSyncEvent(
            articleVersionId,
            null,
            Enums.FinishEventType.MAIN,
            Enums.EventSource.INTERCOM.name()
        );
    }
    
    @testVisible
    public void archiveArticle(
        Id articleVersionId,
        Knowledge__kav articleVersion,
        List<SalesForceService.Categorization> categorizations
    ) {
        List<SideEffect> dmlSideEffects = new List<SideEffect>();
        eventHelper.startSyncEvent(
            articleVersionId,
            0,
            Enums.EventSource.INTERCOM.name()
        );
        
        IntercomArticleArchive.ArchiveResponse response = intercomArticleArchive.archiveArticle(
            articleVersionId,
            articleVersion,
            categorizations
        );
        
        dmlSideEffects.addAll(response.sideEffects);
        
        for (SideEffect sideEffect : dmlSideEffects) {
            sideEffect.operate();
        }
        
        eventHelper.finishSyncEvent(
            articleVersionId,
            response.message,
            Enums.FinishEventType.MAIN,
            Enums.EventSource.INTERCOM.name()
        );
    }
}