public without sharing class ArticleController {
    // UTIL
    
    @testVisible
    private static KnowledgeHelper knowledgeHelper = new KnowledgeHelper();
    
    @testVisible
    private static EventHelper eventHelper = new EventHelper();
    
    @testVisible
    private static SetupService setupService = new SetupService();
    
    @testVisible
    private static ArticleService articleService = new ArticleService();
    
    @testVisible
    private static SyncDataService syncDataService = new SyncDataService();
    
    @testVisible
    private static CategoryService categoryService = new CategoryService();
    
    @testVisible
    private static MediaService mediaService = new MediaService();
    
    @testVisible
    private static ChangeEventService changeEventService = new ChangeEventService();
    
    @testVisible
    private static SalesForceService salesForceService = new SalesForceService();
    
    @testVisible
    private static IntercomIntegrationService intercomIntegrationService = new IntercomIntegrationService();
    
    @testVisible
    private static IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
    
    @testVisible
    private static LogHelper logHelperInstance = new LogHelper();
    
    // QUEUES
    
    @testVisible
    public static QueueFactory queueFactoryInstance = new QueueFactory();
    
    @AuraEnabled
    public static GenericResponse syncArticle(Id articleVersionId) {
        try {
            logHelperInstance.addLog(
                'ArticleController',
                'syncArticle',
                'Sync Started. Article Version ID: ' + articleVersionId
            );
            
            Knowledge__kav articleVersion = articleService.findArticleVersionById(
                articleVersionId
            );
            
            String publishStatus = knowledgeHelper.getArticlePublishStatus(
                articleVersion
            );
            
            logHelperInstance.addLog(
                'ArticleController',
                'syncArticle',
                'publishStatus: ' + publishStatus
            );
            
            if (publishStatus == Enums.PublishStatus.Online.name()) {
                logHelperInstance.addLog('ArticleController', 'syncArticle', 'Online');
                
                startSync(articleVersionId);
            } else if (publishStatus == Enums.PublishStatus.Archived.name()) {
                logHelperInstance.addLog(
                    'ArticleController',
                    'syncArticle',
                    'Archived'
                );
                eventHelper.startSyncEvent(articleVersionId, 0);
                archiveArticle(articleVersionId);
            } else if (publishStatus == Enums.PublishStatus.Draft.name()) {
                throw new GPUserException(GPUserException.SYNC_DRAFT_VERSION);
            }
            
            return new GenericResponse(true, null, null);
        } catch (Exception e) {
            if (e instanceof GPUserException) {
                logHelperInstance.addLog(
                    'ArticleController',
                    'syncArticle',
                    'GPUserException: ' + e.getMessage()
                );
                return new GenericResponse(false, e.getMessage(), null);
            } else {
                logHelperInstance.addLog(
                    'ArticleController',
                    'syncArticle',
                    'Exception: ' + e.getMessage()
                );
                return new GenericResponse(false, CustomMessages.GENERIC_SYNC_FAIL, null);
            }
        }
    }
    
    @testVisible
    private static void startSync(Id articleVersionId) {
        logHelperInstance.addLog(
            'ArticleController',
            'startSync',
            'startSync Started'
        );
        ZendeskOAuthToken token = setupService.getToken();
        ZendeskUser user = setupService.getUser();
        articleService.setOAuthToken(token);
        articleService.setUser(user);
        
        categoryService.setOAuthToken(token);
        categoryService.setUser(user);
        Knowledge__kav articleVersion = articleService.findArticleVersionById(
            articleVersionId
        );
        List<SectionMapping__c> sectionMappings = new List<SectionMapping__c>();
        CategoryService.DeleteSectionsResponse deleteSectionsResponse = new CategoryService.DeleteSectionsResponse();
        
        try {
            logHelperInstance.addLog(
                'ArticleController',
                'startSync',
                'Article status: ' +
                knowledgeHelper.getArticlePublishStatus(articleVersion)
            );
            
            List<ArticleSyncData__c> syncDataList = syncDataService.getSyncedArticles(
                articleVersion.KnowledgeArticleId
            );
            String syncedArticleVersionId = (syncDataList != null &&
                                             syncDataList.size() > 0)
                ? syncDataList.get(0).ArticleVersionId__c
                : null;
            // Update categories
            sectionMappings = categoryService.updateCategories();
            List<CategoryService.Categorization> categorizations = categoryService.getCategorizationsForArticle(
                articleVersionId,
                true
            );
            // Delete sections that were deleted in SF, from ZD
            deleteSectionsResponse = categoryService.deleteSections(
                articleVersionId,
                sectionMappings
            );
            
            if (categorizations.size() == 0 && syncedArticleVersionId == null) {
                //TODO change exception message
                throw new GPUserException(GPUserException.SYNC_NO_EXTERNAL_CATEGORY);
            }
            
            String largeAttachment = checkLargeAttachments(articleVersionId);
            if (largeAttachment != null) {
                throw new GPUserException(
                    GPUserException.SYNC_LARGE_ATTACHMENT + largeAttachment
                );
            }
            
            eventHelper.startSyncEvent(articleVersionId, categorizations.size());
            
            // decide which sections will the article be created, updated or archived in, on Zendesk
            List<ArticleSyncData__c> updateSyncDataList = new List<ArticleSyncData__c>();
            Map<Long, Long> insertSectionIdUserSegmentId = new Map<Long, Long>();
            for (CategoryService.Categorization categorization : categorizations) {
                logHelperInstance.addLog(
                    'ArticleController',
                    'startSync',
                    'Category: ' +
                    categorization.categoryLabel +
                    ' Section: ' +
                    categorization.sectionLabel
                );             
                if (categorization.sectionId == null) {
                    SectionMapping__c sectionMapping = new SectionMapping__c();
                    sectionMapping.SectionName__c = categorization.sectionName;
                    sectionMapping.SectionLabel__c = categorization.sectionLabel;
                    sectionMapping.CategoryName__c = categorization.categoryName;
                    sectionMapping.ZendeskCategoryId__c = String.valueOf(
                        categorization.categoryId
                    );
                    
                    // create section in ZD
                    ZendeskSection section = categoryService.createSection(
                        categorization.categoryId,
                        categorization.sectionLabel
                    );
                    sectionMapping.ZendeskSectionId__c = (section != null)
                        ? String.valueOf(section.id)
                        : '0';
                    categorization.sectionId = Long.valueOf(
                        sectionMapping.ZendeskSectionId__c
                    );
                    
                    if(categorization.subSectionId ==  null){
                        sectionMapping.SubSectionName__c = categorization.subSectionName;
                        sectionMapping.SubSectionLabel__c = categorization.subSectionLabel;
                        
                        // create sub section in ZD
                        ZendeskSection subSection = categoryService.createSubSection(
                            categorization.categoryId,
                            categorization.subSectionLabel,
                            Long.valueOf(sectionMapping.ZendeskSectionId__c )
                        );
                        sectionMapping.ZendeskSubSectionId__c = (subSection != null)
                            ? String.valueOf(subSection.id)
                            : '0';
                        categorization.subSectionId = Long.valueOf(
                            sectionMapping.ZendeskSubSectionId__c
                        );
                    }
                    sectionMappings.add(sectionMapping);
                }
                Long sectionId = categorization.subSectionId != null ?  categorization.subSectionId  : categorization.sectionId;
                ArticleSyncData__c articleSyncData = findBySectionId( syncDataList, sectionId);
                if (articleSyncData != null) {
                    // article is already present in this section in ZD
                    // it will get updated
                    updateSyncDataList.add(articleSyncData);
                    removeBySectionId(syncDataList, sectionId);
                } else {
                    // article is created in this section on ZD
                    insertSectionIdUserSegmentId.put(
                        sectionId,
                        categorization.userSegmentId
                    );
                }
            }
            
            //##### DO ALL CALLOUTS FIRST ##############
            // create empty article for each new section in Zendesk (and a new sync status record)
            List<ArticleSyncData__c> insertSyncDataList = articleService.createEmptyArticles(
                articleVersion,
                insertSectionIdUserSegmentId
            );         
            // clone sync status for sections that it was already published in, in Zendesk
            List<ArticleSyncData__c> updateSyncDataListCloned = articleService.cloneSyncStatuses(
                articleVersion,
                updateSyncDataList
            );  
            // archive article in Zendesk for sections not present anymore on Salesforce
            List<String> archiveZendeskArticleIds = articleService.archiveArticles(
                articleVersion,
                syncDataList,
                deleteSectionsResponse.sectionMappingsToDelete
            );
            
            // Reorder categories
            categoryService.reorderCategories();      
            
            articleService.finishSyncingArticles(
                articleVersion,
                insertSyncDataList,
                updateSyncDataListCloned
            );
            
            //##### DO ALL DB OPERATIONS ##############
            
            syncDataService.clearArticleSyncedVersion(
                articleVersion.KnowledgeArticleId
            );
            
            // archives
            if (syncedArticleVersionId == articleVersionId) {
                // if synced version and the one being synced now is the same one, it means we need to delete previous ArticleSyncData for this version
                syncDataService.deleteArticleSyncData(
                    syncedArticleVersionId,
                    archiveZendeskArticleIds
                );
            } else if (syncedArticleVersionId == null) {
                // if there is no previous synced article version, delete previous articleSyncData with error messages for this version if they exist
                syncDataService.deleteArticleSyncData(
                    articleVersionId,
                    new List<String>{ '0' }
                );
            } else {
                // if a new version is being synced, we just archive ArticleSyncData for previous versions
                syncDataService.updateZendeskArchived(
                    syncedArticleVersionId,
                    archiveZendeskArticleIds
                );
            }
            
            changeEventService.clearAllEventsForArticle(articleVersionId);
            
            eventHelper.finishSyncEvent(
                articleVersionId,
                null,
                Enums.FinishEventType.MAIN
            );
        } catch (Exception e) {
            String message = '';
            String exceptionMessage = null;
            if (e instanceof GPUserException) {
                message = e.getMessage();
            } else {
                message = CustomMessages.GENERIC_SYNC_FAIL;
                exceptionMessage = e.getMessage();
            }
            
            syncDataService.insertArticleSyncDataException(
                articleVersion,
                message,
                exceptionMessage
            );
            
            eventHelper.finishSyncEvent(
                articleVersionId,
                null,
                Enums.FinishEventType.ABORT
            );
        } finally {
            // apply changes in section mappings
            categoryService.upsertSectionMappings(sectionMappings);
            
            // delete sectionMappings that have been deleted, and also its ArticleSyncData associated to these sections
            categoryService.deleteSectionMappings(
                deleteSectionsResponse.sectionMappingsToDelete
            );
            for (
                ArticleSyncData__c syncData : deleteSectionsResponse.syncDataListToDelete
            ) {
                syncDataService.deleteArticleSyncData(
                    syncData.ArticleVersionId__c,
                    new List<String>{ syncData.ZendeskArticleId__c }
                );
            }
            
            // add ArticleSyncData for articles that had their category replaced with a new one, after deleting its previous one in SF
            syncDataService.upsertArticleSyncDataList(
                deleteSectionsResponse.syncDataListToAdd
            );
            System.enqueueJob(new LogHelper(LogHelper.logs));
        }
    }
    
    private static ArticleSyncData__c findBySectionId(
        List<ArticleSyncData__c> syncDataList,
        Long sectionId
    ) {
        for (ArticleSyncData__c syncData : syncDataList) {
            if (syncData.ZendeskSectionId__c == String.valueOf(sectionId)) {
                return syncData;
            }
        }
        return null;
    }
    
    private static void removeBySectionId(
        List<ArticleSyncData__c> syncDataList,
        Long sectionId
    ) {
        for (Integer i = (syncDataList.size() - 1); i >= 0; i--) {
            ArticleSyncData__c syncData = syncDataList[i];
            if (syncData.ZendeskSectionId__c == String.valueOf(sectionId)) {
                syncDataList.remove(i);
                break;
            }
        }
    }
    
    @testVisible
    @future(callout=true)
    public static void archiveArticle(Id articleVersionId) {
        logHelperInstance.addLog(
            'ArticleController',
            'archiveArticle',
            'Archive Started. Article version ID: ' + articleVersionId
        );
        
        ZendeskOAuthToken token = setupService.getToken();
        ZendeskUser user = setupService.getUser();
        articleService.setOAuthToken(token);
        articleService.setUser(user);
        
        String message = '';
        try {
            Knowledge__kav articleVersion = articleService.findArticleVersionById(
                articleVersionId
            );
            
            List<ArticleSyncData__c> articleSyncDataList = syncDataService.findSyncData(
                articleVersionId
            );
            
            Boolean isSynced = syncDataService.isArticleVersionSynced(
                articleSyncDataList
            );
            
            if (!isSynced) {
                throw new GPUserException(GPUserException.ARCHIVE_UNSYNCED_VERSION);
            }
            
            List<ArticleSyncData__c> archiveSyncDataList = new List<ArticleSyncData__c>();
            
            for (ArticleSyncData__c articleSyncData : articleSyncDataList) {
                if (
                    articleSyncData.ZendeskArticleId__c != null &&
                    articleSyncData.ZendeskArticleId__c != '0' &&
                    !articleSyncData.ZendeskArchived__c
                ) {
                    archiveSyncDataList.add(articleSyncData);
                }
            }
            
            List<String> archivedZendeskArticleIds = articleService.archiveArticles(
                articleVersion,
                archiveSyncDataList,
                new List<SectionMapping__c>()
            );
            
            syncDataService.updateZendeskArchived(
                articleVersionId,
                archivedZendeskArticleIds
            );
            
            logHelperInstance.addLog(
                'ArticleController',
                'archiveArticle',
                'Article Archived Successfully'
            );
        } catch (Exception e) {
            logHelperInstance.addLog(
                'ArticleController',
                'archiveArticle',
                'Exception ' + e.getMessage()
            );
            
            if (e instanceof GPUserException) {
                message = e.getMessage();
            } else {
                message = CustomMessages.GENERIC_ARCHIVE_FAIL;
            }
        } finally {
            eventHelper.finishSyncEvent(
                articleVersionId,
                message,
                Enums.FinishEventType.MAIN
            );
            System.enqueueJob(new LogHelper(LogHelper.logs));
        }
    }
    
    @AuraEnabled
    public static GenericResponse getZendeskSyncStatus(Id articleVersionId) {
        try {
            SyncStatus syncStatus = new SyncStatus();
            
            Boolean hasExternalCategory = categoryService.articleHasExternalCategories(
                articleVersionId
            );
            
            syncStatus.show = hasExternalCategory;
            
            List<ArticleSyncData__c> dataList = syncDataService.findSyncData(
                articleVersionId
            );
            
            ArticleSyncData__c data = null;
            if (dataList.size() == 0) {
                syncStatus.status = 0;
                syncStatus.isSyncedVersion = false;
            } else {
                data = dataList[0];
                
                syncStatus.lastSync = data.Last_sync__c;
                syncStatus.statusMessage = data.Status_message__c;
                syncStatus.syncDataId = data.Id;
                syncStatus.isSyncedVersion = data.Is_Synced__c;
                syncStatus.status = data.Zendesk_Sync_Status__c;
            }
            
            Knowledge__kav articleVersion = articleService.findArticleVersionById(
                articleVersionId
            );
            
            Knowledge__kav syncedArticleVersion = articleService.getSyncedVersionForArticle(
                articleVersion.KnowledgeArticleId
            );
            if (syncedArticleVersion != null) {
                syncStatus.syncedVersion = syncedArticleVersion.VersionNumber;
            }
            
            if (syncStatus.isSyncedVersion) {
                String publishStatus = knowledgeHelper.getArticlePublishStatus(
                    articleVersion
                );
                if (publishStatus == Enums.PublishStatus.Online.name()) {
                    Boolean categoriesOk = categoryService.checkArticleCategories(
                        articleVersionId
                    );
                    if (!categoriesOk) {
                        syncStatus.status = 3;
                        syncStatus.statusMessage = CustomMessages.OUTDATED_CATEGORIES;
                    } else {
                        Integer topicEventCount = changeEventService.getArticleEventCount(
                            articleVersionId,
                            Enums.ChangeEventType.TOPIC
                        );
                        
                        if (topicEventCount > 0) {
                            syncStatus.status = 3;
                            syncStatus.statusMessage = CustomMessages.OUTDATED_TOPICS;
                        } else {
                            Integer attachmentEventCount = changeEventService.getArticleEventCount(
                                articleVersionId,
                                Enums.ChangeEventType.ATTACHMENT
                            );
                            
                            if (attachmentEventCount > 0) {
                                syncStatus.status = 3;
                                syncStatus.statusMessage = CustomMessages.OUTDATED_ATTACHMENTS;
                            }
                        }
                    }
                } else if (publishStatus == Enums.PublishStatus.Archived.name()) {
                    if (syncStatus.status == 1) {
                        if (!data.ZendeskArchived__c) {
                            syncStatus.status = 3;
                            syncStatus.statusMessage = CustomMessages.OUTDATED_ARCHIVE;
                        } else {
                            syncStatus.status = 4;
                        }
                    }
                }
            } else if (syncStatus.status != 2) {
                syncStatus.status = 0;
            }
            
            return new GenericResponse(true, null, syncStatus);
        } catch (Exception e) {
            if (e instanceof GPUserException) {
                logHelperInstance.addLog(
                    'ArticleController',
                    'getZendeskSyncStatus',
                    'GPUserException: ' + e.getMessage()
                );
                return new GenericResponse(false, e.getMessage(), null);
            } else {
                logHelperInstance.addLog(
                    'ArticleController',
                    'getZendeskSyncStatus',
                    'Exception: ' + e.getMessage()
                );
                return new GenericResponse(
                    false,
                    CustomMessages.GENERIC_GET_SYNC_STATUS_FAIL,
                    null
                );
            }
        } finally {
            System.enqueueJob(new LogHelper(LogHelper.logs));
        }
    }
    
    @AuraEnabled
    public static GenericResponse archiveOnSalesforce(Id articleVersionId) {
        try {
            eventHelper.startSyncEvent(articleVersionId, 0);
            eventHelper.startSyncEvent(articleVersionId, 0, Enums.EventSource.INTERCOM.name());
            
            Knowledge__kav articleVersion = articleService.findArticleVersionById(
                articleVersionId
            );
            
            String articleId = articleVersion.KnowledgeArticleId;
            
            knowledgeHelper.archiveArticle(articleId);
            
            eventHelper.finishSyncEvent(
                articleVersionId,
                null,
                Enums.FinishEventType.MAIN
            );
            
            eventHelper.finishSyncEvent(
                articleVersionId,
                null,
                Enums.FinishEventType.MAIN,
                Enums.EventSource.INTERCOM.name()
            );
            
            return new GenericResponse(true, null, null);
        } catch (Exception e) {
            if (e instanceof GPUserException) {
                logHelperInstance.addLog(
                    'ArticleController',
                    'archiveOnSalesforce',
                    'GPUserException: ' + e.getMessage()
                );
                return new GenericResponse(false, e.getMessage(), null);
            } else {
                logHelperInstance.addLog(
                    'ArticleController',
                    'archiveOnSalesforce',
                    'Exception: ' + e.getMessage()
                );
                return new GenericResponse(
                    false,
                    CustomMessages.GENERIC_ARCHIVE_SF_FAIL,
                    null
                );
            }
        } finally {
            System.enqueueJob(new LogHelper(LogHelper.logs));
        }
    }
    
    @AuraEnabled
    public static GenericResponse canArchiveOnSalesforce(Id knowledgeArticleId) {
        try {
            Boolean responseObj = !articleService.existsDraftVersionOfArticle(
                knowledgeArticleId
            );
            
            return new GenericResponse(true, null, responseObj);
        } catch (Exception e) {
            if (e instanceof GPUserException) {
                logHelperInstance.addLog(
                    'ArticleController',
                    'canArchiveOnSalesforce',
                    'GPUserException: ' + e.getMessage()
                );
                return new GenericResponse(false, e.getMessage(), null);
            } else {
                logHelperInstance.addLog(
                    'ArticleController',
                    'canArchiveOnSalesforce',
                    'Exception: ' + e.getMessage()
                );
                return new GenericResponse(
                    false,
                    CustomMessages.GENERIC_CAN_ARCHIVE_SF_FAIL,
                    null
                );
            }
        } finally {
            System.enqueueJob(new LogHelper(LogHelper.logs));
        }
    }
    
    public static String checkLargeAttachmentsSync(Id articleId) {
        List<ContentDocumentLink> documentLinks = mediaService.getArticleFiles(
            articleId
        );
        
        for (ContentDocumentLink documentLink : documentLinks) {
            ContentVersion content = mediaService.getContentVersion(
                documentLink.ContentDocumentId
            );
            String fileContent = EncodingUtil.convertToHex(content.VersionData);
            
            // check if lenght of blob is larger than limit
            if (
                fileContent.length() > (Limits.getLimitHeapSize()) ||
                Limits.getHeapSize() > Limits.getLimitHeapSize()
            ) {
                return content.Title + '.' + content.FileExtension;
            }
        }
        
        return null;
    }
    
    public static String checkLargeAttachments(Id articleId) {
        List<ContentDocumentLink> documentLinks = mediaService.getArticleFiles(
            articleId
        );
        
        for (ContentDocumentLink documentLink : documentLinks) {
            ContentVersion content = mediaService.getContentVersion(
                documentLink.ContentDocumentId
            );
            String fileContent = EncodingUtil.convertToHex(content.VersionData);
            
            // check if lenght of blob is larger than limit
            // limit for asynchronous calls is double than for synchronous
            if (
                fileContent.length() > (Limits.getLimitHeapSize() * 2) ||
                Limits.getHeapSize() > Limits.getLimitHeapSize() * 2
            ) {
                return content.Title + '.' + content.FileExtension;
            }
        }
        
        return null;
    }
    
    @AuraEnabled
    public static GenericResponse intercomStartSync(Id articleVersionId) {
        try {
            logHelperInstance.addLog(
                'ArticleController',
                'intercomStartSync',
                'Sync Started. Article Version ID: ' + articleVersionId
            );
            
            String largeAttachment = checkLargeAttachmentsSync(articleVersionId);
            if (largeAttachment != null) {
                throw new GPUserException(
                    GPUserException.SYNC_LARGE_ATTACHMENT + largeAttachment
                );
            }
            
            Knowledge__kav articleVersion = salesForceService.getArticleVersion(
                articleVersionId
            );
            
            String publishStatus = knowledgeHelper.getArticlePublishStatus(
                articleVersion
            );
            
            if (publishStatus == Enums.PublishStatus.Draft.name()) {
                throw new GPUserException(GPUserException.SYNC_DRAFT_VERSION);
            } else {
                // Get all salesforce categorizations for this article version (multiple sections etc)
                List<SalesForceService.Categorization> articleCategorizations = salesForceService.getArticleCategories(
                    articleVersionId
                );
                
                intercomIntegrationService.authenticate();
                
                if (publishStatus == Enums.PublishStatus.Online.name()) {
                    // Get all salesforce categorizations
                    List<SalesForceService.Categorization> allCategorizations = salesForceService.getCategorizations();
                    
                    intercomIntegrationService.syncArticle(
                        articleVersionId,
                        articleVersion,
                        allCategorizations,
                        articleCategorizations
                    );
                } else if (publishStatus == Enums.PublishStatus.Archived.name()) {
                    intercomIntegrationService.archiveArticle(
                        articleVersionId,
                        articleVersion,
                        articleCategorizations
                    );
                }
            }
            return new GenericResponse(true, null, null);
        } catch (Exception e) {
            if (e instanceof GPUserException) {
                logHelperInstance.addLog(
                    'ArticleController',
                    'intercomStartSync',
                    'GPUserException: ' + e.getMessage()
                );
                return new GenericResponse(false, e.getMessage(), null);
            } else {
                logHelperInstance.addLog(
                    'ArticleController',
                    'intercomStartSync',
                    'Exception: ' + e.getMessage()
                );
                return new GenericResponse(false, CustomMessages.GENERIC_SYNC_FAIL, null);
            }
        } finally {
            System.enqueueJob(new LogHelper(LogHelper.logs));
        }
    }
    
    @AuraEnabled
    public static GenericResponse getIntercomSyncStatus(Id articleVersionId) {
        try {
            SyncStatus syncStatus = new SyncStatus();
            
            syncStatus.show = categoryService.articleHasExternalCategories(
                articleVersionId
            );
            
            List<IntercomArticleSyncData__c> syncedArticles = intercomSyncDataService.findSyncData(
                articleVersionId
            );
            
            IntercomArticleSyncData__c syncedArticle = null;
            if (syncedArticles.size() == 0) {
                syncStatus.status = 0;
                syncStatus.isSyncedVersion = false;
            } else {
                syncedArticle = syncedArticles[0];
                syncStatus.lastSync = syncedArticle.LastSync__c;
                syncStatus.statusMessage = syncedArticle.StatusMessage__c;
                syncStatus.syncDataId = syncedArticle.Id;
                syncStatus.isSyncedVersion = syncedArticle.IsSynced__c;
                syncStatus.status = syncedArticle.IntercomSyncStatus__c;
            }
            
            Knowledge__kav articleVersion = articleService.findArticleVersionById(
                articleVersionId
            );
            
            Knowledge__kav syncedArticleVersion = intercomSyncDataService.getSyncedVersionForArticle(
                articleVersion.KnowledgeArticleId
            );
            
            if (syncedArticleVersion != null) {
                syncStatus.syncedVersion = syncedArticleVersion.VersionNumber;
            }
            
            if (syncStatus.isSyncedVersion) {
                String publishStatus = knowledgeHelper.getArticlePublishStatus(
                    articleVersion
                );
                
                if (publishStatus == Enums.PublishStatus.Online.name()) {
                    Boolean categoriesOk = intercomSyncDataService.checkArticleCategories(
                        articleVersion
                    );
                    
                    if (!categoriesOk) {
                        syncStatus.status = 3;
                        syncStatus.statusMessage = CustomMessages.INTERCOM_OUTDATED_CATEGORIES;
                    }
                } else if (publishStatus == Enums.PublishStatus.Archived.name()) {
                    if (syncStatus.status == 1) {
                        if (!syncedArticle.IntercomArchived__c) {
                            syncStatus.status = 3;
                            syncStatus.statusMessage = CustomMessages.INTERCOM_OUTDATED_ARCHIVE;
                        } else {
                            syncStatus.status = 4;
                        }
                    }
                }
            } else if (syncStatus.status != 2) {
                syncStatus.status = 0;
            }
            
            return new GenericResponse(true, null, syncStatus);
        } catch (Exception e) {
            if (e instanceof GPUserException) {
                logHelperInstance.addLog(
                    'ArticleController',
                    'getIntercomSyncStatus',
                    'GPUserException: ' + e.getMessage()
                );
                return new GenericResponse(false, e.getMessage(), null);
            } else {
                logHelperInstance.addLog(
                    'ArticleController',
                    'getIntercomSyncStatus',
                    'Exception: ' + e.getMessage()
                );
                return new GenericResponse(
                    false,
                    CustomMessages.GENERIC_GET_SYNC_STATUS_FAIL,
                    null
                );
            }
        } finally {
            System.enqueueJob(new LogHelper(LogHelper.logs));
        }
    } 
}