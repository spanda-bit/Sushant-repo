public class CategoryService extends BaseService {
    // DAO
    
    @testVisible
    private CustomMetadataDAO metadataDAO = new CustomMetadataDAO();
    
    @testVisible
    private DataCategoryDAO dataCategoryDAO = new DataCategoryDAO();
    
    @testVisible
    private SectionMappingDAO sectionMappingDAO = new SectionMappingDAO();
    
    @testVisible
    private ArticleSyncDataDAO articleSyncDataDAO = new ArticleSyncDataDAO();
    
    // API
    
    @testVisible
    private ZendeskArticleAPI zendeskArticleAPI = new ZendeskArticleAPI();
    
    @testVisible
    private ZendeskCategoryAPI zendeskCategoryAPI = new ZendeskCategoryAPI();
    
    @testVisible
    private ZendeskSectionAPI zendeskSectionAPI = new ZendeskSectionAPI();
    
    @testVisible
    private ZendeskUserSegmentAPI zendeskUserSegmentAPI = new ZendeskUserSegmentAPI();
    
    @testVisible
    private ZendeskTranslationAPI zendeskTranslationAPI = new ZendeskTranslationAPI();
    
    // SERVICE
    
    @testVisible
    private ArticleService articleService = new ArticleService();
    
    @testVisible
    private SyncDataService syncDataService = new SyncDataService();
    
    @testVisible
    private LogHelper logHelperInstance = new LogHelper();
    
    // PARAMETERS
    
    private final String ZENDESK_LOCALE = metadataDAO.getZendeskLocale();
    private final String EXTERNAL_CATEGORY_NAME = metadataDAO.getZendeskExternalCategoryName();
    private final String ADMINS_USER_SEGMENT_ID = metadataDAO.getAdminsUserSegmentId();
    private final String PROFESSIONAL_CATEGORY_NAME = metadataDAO.getZendeskProfessionalCategoryName();
    private final String CUSTOMER_CATEGORY_NAME = metadataDAO.getZendeskCustomerCategoryName();
    
    public CategoryService() {
    }
    
    public CategoryService(ZendeskOAuthToken token, ZendeskUser user) {
        zendeskArticleAPI = new ZendeskArticleAPI(token, user);
        zendeskCategoryAPI = new ZendeskCategoryAPI(token, user);
        zendeskSectionAPI = new ZendeskSectionAPI(token, user);
        zendeskUserSegmentAPI = new ZendeskUserSegmentAPI(token, user);
        zendeskTranslationAPI = new ZendeskTranslationAPI(token, user);
        articleService = new ArticleService(token, user);
    }
    
    @testVisible
    public class Categorization {
        public String categoryLabel;
        public String sectionLabel;
        public String subSectionLabel;
        public String categoryName;
        public String sectionName;
        public String subSectionName;
        public Long categoryId;
        public Long sectionId;
        public Long subSectionId;
        public Long userSegmentId;
    }
    
    @testVisible
    public class DeleteSectionsResponse {
        public List<SectionMapping__c> sectionMappingsToDelete;
        public List<ArticleSyncData__c> syncDataListToDelete;
        public List<ArticleSyncData__c> syncDataListToAdd;
        
        public DeleteSectionsResponse() {
            sectionMappingsToDelete = new List<SectionMapping__c>();
            syncDataListToDelete = new List<ArticleSyncData__c>();
            syncDataListToAdd = new List<ArticleSyncData__c>();
        }
    }
    
    public override void setOAuthToken(ZendeskOAuthToken token) {
        this.token = token;
        this.zendeskCategoryAPI.setOAuthToken(token);
        this.zendeskArticleAPI.setOAuthToken(token);
        this.zendeskTranslationAPI.setOAuthToken(token);
        this.zendeskSectionAPI.setOAuthToken(token);
        this.zendeskUserSegmentAPI.setOAuthToken(token);
        this.articleService.setOAuthToken(token);
    }
    
    public override void setUser(ZendeskUser user) {
        this.user = user;
        this.zendeskCategoryAPI.setUser(user);
        this.zendeskArticleAPI.setUser(user);
        this.zendeskTranslationAPI.setUser(user);
        this.zendeskSectionAPI.setUser(user);
        this.zendeskUserSegmentAPI.setUser(user);
        this.articleService.setUser(user);
    }
    
    public List<ZendeskArticle> listForSection(Long sectionId) {
        return zendeskArticleAPI.listForSection(ZENDESK_LOCALE, sectionId);
    }
    
    public void updateArticlePosition(Map<Long, Integer> articlePositions) {
        for (Long key : articlePositions.keySet()) {
            Integer position = articlePositions.get(key);
            ZendeskArticle article = new ZendeskArticle();
            article.position = position;
            article.id = key;
            zendeskArticleAPI.updateArticle(ZENDESK_LOCALE, article);
        }
    }
    
    public List<SectionMapping__c> updateCategories() {
        List<SectionMapping__c> sectionMappings = new List<SectionMapping__c>();
        List<SectionMapping__c> sectionMappingsUpdates = new List<SectionMapping__c>();
        List<Categorization> categorizations = getAllCategorizations();
        List<ZendeskCategory> categories = zendeskCategoryAPI.getCategories(
            ZENDESK_LOCALE
        );
        List<ZendeskSection> sections = zendeskSectionAPI.getSections(
            ZENDESK_LOCALE
        );
        Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingRec = getSectionMappingsByName();
        Map<String, SectionMapping__c> mapOfSubSectionNameAndSectionMapingRec = getSubSectionMappingsByName();
        Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingParent = new Map<String, SectionMapping__c>();
        for (Categorization categorization : categorizations) {
            // check if ZD section has already been mapped to SF
            SectionMapping__c sectionMapping =  mapOfSectionNameAndSectionMapingRec.containsKey(categorization.sectionName) 
                ? mapOfSectionNameAndSectionMapingRec.get(categorization.sectionName) : null;
            // check if ZD sub section has already been mapped to SF
            SectionMapping__c subSectionMapping = mapOfSubSectionNameAndSectionMapingRec.containsKey(categorization.subSectionName) 
                ? mapOfSubSectionNameAndSectionMapingRec.get(categorization.subSectionName) : null;
            // Get ZD category Id for the selected category in SF
            categorization.categoryId = getCategoryId(
                categorization.categoryLabel,
                categories
            );
            if (sectionMapping == null || subSectionMapping == null) {
                // Section has not been mapped, create new sectionMapping
                if (categorization.categoryId != null) {
                    // Get ZD section Id for the selected section in SF
                    categorization.sectionId = getSectionId(
                        categorization.categoryId,
                        categorization.sectionLabel,
                        sections
                    );
                    
                    sectionMapping = new SectionMapping__c();
                    sectionMapping.SectionName__c = categorization.sectionName;
                    sectionMapping.SectionLabel__c = categorization.sectionLabel;
                    sectionMapping.CategoryName__c = categorization.categoryName;
                    sectionMapping.ZendeskCategoryId__c = String.valueOf(
                        categorization.categoryId
                    );
                    if (categorization.sectionId == null && categorization.subSectionName == null) {
                        // create section in ZD                        
                        ZendeskSection section = createSection(
                            categorization.categoryId,
                            categorization.sectionLabel
                        );
                        sectionMapping.ZendeskSectionId__c = (section != null) ? String.valueOf(section.id) : '0';
                    } else {
                        // add SectionMapping for this section
                        sectionMapping.ZendeskSectionId__c = categorization.sectionId != null ? String.valueOf(categorization.sectionId) : '0';
                    }
                    if(subSectionMapping == null){
                        //Is update sub section to section categories
                        if(categorization.subSectionName == null ){
                            SectionMapping__c subSectionRec = mapOfSubSectionNameAndSectionMapingRec.containsKey(categorization.sectionName) 
                                ? mapOfSubSectionNameAndSectionMapingRec.get(categorization.sectionName) : null;
                            // update sub section to section
                            if(subSectionRec != null){      
                                ZendeskSection section = new ZendeskSection();
                                section.category_id = categorization.categoryId;
                                section.id = Long.valueOf(subSectionRec.ZendeskSubSectionId__c);
                                section = zendeskSectionAPI.updateSection(ZENDESK_LOCALE, section);
                                if (section != null) {
                                    sectionMapping.Id = subSectionRec.Id;
                                    sectionMapping.ZendeskSectionId__c = subSectionRec.ZendeskSubSectionId__c;
                                    sectionMapping.SubSectionName__c ='';
                                    sectionMapping.SubSectionLabel__c = '';
                                    sectionMapping.ZendeskSubSectionId__c  = '0';
                                }
                            }
                        }
                        else if(categorization.subSectionName != null) {
                            SectionMapping__c sectionMappingRec =  mapOfSectionNameAndSectionMapingRec.containsKey(categorization.subSectionName) 
                                ? mapOfSectionNameAndSectionMapingRec.get(categorization.subSectionName) : null;
                           
                            //Update section to sub section
                            if(sectionMappingRec != null){
                                ZendeskSection section = new ZendeskSection();
                                section.category_id = categorization.categoryId;
                                section.id = Long.valueOf(sectionMappingRec.ZendeskSectionId__c);
                                section.parent_section_id = Long.valueOf(sectionMapping.ZendeskSectionId__c);
                                
                                section = zendeskSectionAPI.updateSection(ZENDESK_LOCALE, section);
                                if (section != null) {
                                    sectionMapping.Id = sectionMappingRec.Id;
                                    sectionMapping.SectionName__c = categorization.sectionName;
                                    sectionMapping.SectionLabel__c = categorization.sectionLabel;
                                    sectionMapping.ZendeskSectionId__c = sectionMapping.ZendeskSectionId__c;
                                    sectionMapping.SubSectionName__c = categorization.subSectionName;
                                    sectionMapping.SubSectionLabel__c = categorization.subSectionLabel;
                                    sectionMapping.ZendeskSubSectionId__c  = sectionMappingRec.ZendeskSectionId__c;
                                }                                
                            }
                            else{
                                sectionMapping.SubSectionName__c = categorization.subSectionName;
                                sectionMapping.SubSectionLabel__c = categorization.subSectionLabel;
                                // Get ZD sub section Id for the selected section in SF
                                categorization.subSectionId = getSectionId(
                                    categorization.categoryId,
                                    categorization.subSectionLabel,
                                    sections
                                );
                                if (categorization.subSectionId == null) {
                                    // create Sub section in ZD
                                    Long sectionParentId = sectionMapping.ZendeskSectionId__c != null 
                                        ? Long.valueof(sectionMapping.ZendeskSectionId__c) : Long.valueof(mapOfSectionNameAndSectionMapingParent.get(categorization.sectionName).ZendeskSectionId__c);
                                    
                                    ZendeskSection subSection = createSubSection(
                                        categorization.categoryId,
                                        categorization.subSectionLabel,
                                        sectionParentId
                                    );
                                    sectionMapping.ZendeskSectionId__c = String.valueof(sectionParentId);
                                    sectionMapping.ZendeskSubSectionId__c = (subSection != null)? String.valueOf(subSection.id) : '0';
                                } else {
                                    // add subSectionMapping for this sub section
                                    sectionMapping.ZendeskSubSectionId__c = String.valueOf( categorization.subSectionId);
                                }
                            }
                        } 
                    }
                    if(!mapOfSectionNameAndSectionMapingParent.containsKey(sectionMapping.SectionName__c) 
                       && sectionMapping.SubSectionName__c == null){
                           mapOfSectionNameAndSectionMapingParent.put(sectionMapping.SectionName__c,sectionMapping);
                       }
                    sectionMappings.add(sectionMapping);
                }
            } else {
                
                Boolean changed = false;
                if (categorization.sectionLabel != sectionMapping.SectionLabel__c) {
                    // update section's name in ZD
                    Boolean updatedSectionLabel = updateSectionLabel(
                        Long.valueOf(sectionMapping.ZendeskSectionId__c),
                        categorization.sectionLabel
                    );
                    // section was correctly updated in ZD, update now SectionMapping
                    if (updatedSectionLabel) {
                        sectionMapping.SectionLabel__c = categorization.sectionLabel;
                        changed = true;
                    }
                }
                if (categorization.subSectionLabel != subSectionMapping.SubSectionLabel__c) {
                    // update Sub section's name in ZD
                    Boolean updatedSubSectionLabel = updateSectionLabel(
                        Long.valueOf(subSectionMapping.ZendeskSubSectionId__c),
                        categorization.subSectionLabel
                    );
                    // Sub section was correctly updated in ZD, update now SectionMapping
                    if (updatedSubSectionLabel) {
                        sectionMapping.id = subSectionMapping.id;
                        sectionMapping.SubSectionLabel__c = categorization.subSectionLabel;
                        sectionMapping.SubSectionName__c = categorization.subSectionName;
                        sectionMapping.ZendeskSubSectionId__c = subSectionMapping.ZendeskSubSectionId__c;
                        changed = true;
                    }
                }
                
                if (categorization.categoryName != sectionMapping.CategoryName__c) {
                    // update section's category id in ZD
                    ZendeskSection section = new ZendeskSection();
                    section.category_id = categorization.categoryId;
                    section.id = Long.valueOf(sectionMapping.ZendeskSectionId__c);
                    section = zendeskSectionAPI.updateSection(ZENDESK_LOCALE, section);
                    if (section != null) {
                        sectionMapping.CategoryName__c = categorization.categoryName;
                        sectionMapping.ZendeskCategoryId__c = String.valueOf(
                            categorization.categoryId
                        );
                        
                        // Get all articles synced for this section
                        List<ArticleSyncData__c> syncDataList = articleSyncDataDAO.findSyncDataBySection(
                            sectionMapping.ZendeskSectionId__c
                        );
                        // Get new category user segment
                        List<ZendeskUserSegment> userSegments = zendeskUserSegmentAPI.getUserSegments();
                        Long userSegmentId = getUserSegmentId(
                            categorization.categoryLabel,
                            userSegments
                        );
                        // Assign new user segment to all articles from this section
                        for (ArticleSyncData__c syncData : syncDataList) {
                            ZendeskArticle article = new ZendeskArticle();
                            article.id = Long.valueOf(syncData.ZendeskArticleId__c);
                            article.user_segment_id = Long.valueOf(syncData.User_Segment_Id__c) != null ? Long.valueOf(syncData.User_Segment_Id__c) : userSegmentId;
                            zendeskArticleAPI.updateArticle(ZENDESK_LOCALE, article);
                        }
                        changed = true;
                    }
                }
                
                if (changed) {
                    sectionMappings.add(sectionMapping);
                }
            }
        }
        
        
        return sectionMappings;
    }
    
    private static Map<String, SectionMapping__c> getSectionMappingsByName() {
        Map<String, SectionMapping__c> sectionMap = new Map<String, SectionMapping__c>();
        List<SectionMapping__c> listSectionMappingRec = [SELECT Id, SectionName__c, ZendeskSectionId__c, SectionLabel__c, CategoryName__c, 
                                                         ZendeskCategoryId__c, SubSectionLabel__c, SubSectionName__c, ZendeskSubSectionId__c 
                                                         FROM SectionMapping__c  WHERE SectionName__c != null AND SubSectionName__c = null];
        if(!listSectionMappingRec.isEmpty()){
            for (SectionMapping__c mapping : listSectionMappingRec) {
                if(!sectionMap.containsKey(mapping.SubSectionName__c)){
                    sectionMap.put(mapping.SectionName__c, mapping);
                }
            }
        }
        return sectionMap;
    }
    
    private static Map<String, SectionMapping__c> getSubSectionMappingsByName() {
        Map<String, SectionMapping__c> subSectionMap = new Map<String, SectionMapping__c>();
        List<SectionMapping__c> listSectionMappingRec = [SELECT Id, SectionName__c, ZendeskSectionId__c, SectionLabel__c, CategoryName__c, 
                                                         ZendeskCategoryId__c, SubSectionLabel__c, SubSectionName__c, ZendeskSubSectionId__c 
                                                         FROM SectionMapping__c  WHERE SubSectionName__c != null];
        if(!listSectionMappingRec.isEmpty()){
            for (SectionMapping__c mapping : listSectionMappingRec) {
                if(!subSectionMap.containsKey(mapping.SubSectionName__c)){
                    subSectionMap.put(mapping.SubSectionName__c, mapping);
                }
            }
        }
        return subSectionMap;
    }
    
    public List<Categorization> getCategorizationsForArticle(
        ID articleVersionId,
        Boolean getUserSegments
    ) {
        List<ZendeskCategory> categories = zendeskCategoryAPI.getCategories(
            ZENDESK_LOCALE
        );
        List<ZendeskSection> sections = zendeskSectionAPI.getSections(
            ZENDESK_LOCALE
        );
        List<ZendeskUserSegment> userSegments = null;
        if (getUserSegments) {
            userSegments = zendeskUserSegmentAPI.getUserSegments();
        }
        
        List<Knowledge__DataCategorySelection> dataCategories = dataCategoryDAO.findDataCategoriesByArticleId(
            articleVersionId
        );
        List<Categorization> categorizations = new List<Categorization>();
        for (Knowledge__DataCategorySelection dataCategory : dataCategories) {
            if (dataCategory.DataCategoryGroupName == EXTERNAL_CATEGORY_NAME) {
                CategoryService.Categorization categorization = dataCategoryDAO.getCategorization(
                    dataCategory
                );
                
                if (
                    categorization.categoryLabel != null &&
                    categorization.sectionLabel != null
                ) {
                    categorization.categoryId = getCategoryId(
                        categorization.categoryLabel,
                        categories
                    );
                    
                    categorization.sectionId = getSectionId(
                        categorization.categoryId,
                        categorization.sectionLabel,
                        sections
                    );
                    
                    categorization.subSectionId = getSectionId(
                        categorization.categoryId,
                        categorization.subSectionLabel,
                        sections
                    );
                    
                    if (getUserSegments) {
                        categorization.userSegmentId = getUserSegmentId(
                            categorization.categoryLabel,
                            userSegments
                        );
                    }
                    
                    logHelperInstance.addLog(
                        'CategoryService',
                        'getCategorizationsForArticle',
                        'categoryLabel: ' +
                        categorization.categoryLabel +
                        ', sectionLabel: ' +
                        categorization.sectionLabel +
                        ', categoryId: ' +
                        categorization.categoryId +
                        ', sectionId: ' +
                        categorization.sectionId +
                        ', userSegmentId: ' +
                        categorization.userSegmentId +
                        ', sectionName: ' +
                        categorization.sectionName
                    );
                    
                    categorizations.add(categorization);
                }
            }
        }
        return categorizations;
    }
    
    public void upsertSectionMappings(List<SectionMapping__c> sectionMappings) {
        Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingRec = getSectionMappingsByName();
        Map<String, SectionMapping__c> mapOfSubSectionNameAndSectionMapingRec = getSubSectionMappingsByName();
        // insert SectionMapping
        for (SectionMapping__c sectionMapping : sectionMappings) {
            logHelperInstance.addLog(
                'CategoryService',
                'upsertSectionMappings',
                'Inserting SectionMapping: SectionName__c ' +
                sectionMapping.SectionName__c +
                ' ZendeskSectionId__c: ' +
                sectionMapping.ZendeskSectionId__c
            );
            
            sectionMappingDAO.upsertSectionMapping(sectionMapping,mapOfSectionNameAndSectionMapingRec,mapOfSubSectionNameAndSectionMapingRec);
        }
    }
    
    public void deleteSectionMappings(List<SectionMapping__c> sectionMappings) {
        // delete SectionMapping
        for (SectionMapping__c sectionMapping : sectionMappings) {
            logHelperInstance.addLog(
                'CategoryService',
                'deleteSectionMappings',
                'Deleting SectionMapping: SectionName__c ' +
                sectionMapping.SectionName__c +
                ' ZendeskSectionId__c: ' +
                sectionMapping.ZendeskSectionId__c
            );
            
            sectionMappingDAO.deleteSectionMapping(sectionMapping);
        }
    }
    
    public ZendeskSection createSection(Long categoryId, String sectionLabel) {
        ZendeskSection section = new ZendeskSection();
        section.category_id = categoryId;
        section.name = sectionLabel;
        
        section = zendeskSectionAPI.createSection(ZENDESK_LOCALE, section);
        
        if (section == null) {
            logHelperInstance.addLog(
                'CategoryService',
                'createSection',
                'Zendesk API Error: Failed to create section. categoryId: ' +
                categoryId +
                ' sectionLabel: ' +
                sectionLabel
            );
        }
        return section;
    }
    
    public ZendeskSection createSubSection(Long categoryId, String sectionLabel,Long parentSubSectionId) {
        ZendeskSection section = new ZendeskSection();
        section.category_id = categoryId;
        section.name = sectionLabel;
        section.parent_section_id = parentSubSectionId;
        section = zendeskSectionAPI.createSection(ZENDESK_LOCALE, section);
        
        if (section == null) {
            logHelperInstance.addLog(
                'CategoryService',
                'createSection',
                'Zendesk API Error: Failed to create section. categoryId: ' +
                categoryId +
                ' sectionLabel: ' +
                sectionLabel
            );
        }
        return section;
    }
    
    @TestVisible
    private Boolean updateSectionLabel(Long sectionId, String sectionLabel) {
        logHelperInstance.addLog(
            'CategoryService',
            'updateSectionLabel',
            'sectionId: ' +
            sectionId +
            ', sectionLabel: ' +
            sectionLabel
        );
        
        ZendeskTranslation translation = new ZendeskTranslation();
        translation.title = sectionLabel;
        
        ZendeskTranslation updatedTranslation = zendeskTranslationAPI.updateSectionTranslation(
            String.valueOf(sectionId),
            ZENDESK_LOCALE,
            translation
        );
        
        if (updatedTranslation == null) {
            logHelperInstance.addLog(
                'CategoryService',
                'updateSectionLabel',
                'Zendesk API Error: Failed to update section\'s name. sectionId: ' +
                sectionId +
                ' sectionLabel: ' +
                sectionLabel
            );
            
            return false;
        }
        return true;
    }
    
    public DeleteSectionsResponse deleteSections(
        String articleVersionId,
        List<SectionMapping__c> sectionMappingsToUpdate
    ) {
        DeleteSectionsResponse result = new DeleteSectionsResponse();
        List<SectionMapping__c> sectionMappings = sectionMappingDAO.getAllSectionMappings();
        List<Categorization> allCategorizations = getAllCategorizations();
        
        // Get all external data categories unique names
        List<String> dataCategoriesNames = new List<String>();
        for (Categorization categorization : allCategorizations) {
            if(categorization.subSectionName == null){
                dataCategoriesNames.add(categorization.sectionName);    
            }
        }
        
        // Get all sectionIds that were added to update, in order not to delete them
        Map<String, String> sectionsToUpdate = new Map<String, String>();
        for (SectionMapping__c sectionMappingToUpdate : sectionMappingsToUpdate) {  
            if(sectionMappingToUpdate.id == null){
                sectionsToUpdate.put( String.valueOf(sectionMappingToUpdate.ZendeskSectionId__c),String.valueOf(sectionMappingToUpdate.SectionName__c));            
            }else{
                 dataCategoriesNames.add(String.valueOf(sectionMappingToUpdate.SubSectionName__c));
            }
        }
        for (SectionMapping__c sectionMapping : sectionMappings) {
            // delete section from ZD if a section previously mapped does not exist anymore in SF
            // except if it has been added to update
            if (!dataCategoriesNames.contains(sectionMapping.SectionName__c) &&
                !sectionsToUpdate.containsKey(String.valueOf(sectionMapping.ZendeskSectionId__c))) 
            {
                Boolean deleteOk = zendeskSectionAPI.deleteSection(
                    ZENDESK_LOCALE,
                    String.valueOf(sectionMapping.ZendeskSectionId__c)
                );
                if (deleteOk) {
                    // Add sectionMapping to be deleted
                    result.sectionMappingsToDelete.add(sectionMapping);
                    
                    // Get all articles synced for this section and assign them to be deleted from ArticleSyncData
                    result.syncDataListToDelete = articleSyncDataDAO.findSyncDataBySection(
                        sectionMapping.ZendeskSectionId__c
                    );
                    
                    // Check if user has replaced deleted section with another one, if so add ArticleSyncDatas for this new section
                    for (ArticleSyncData__c syncData : result.syncDataListToDelete) {
                        Knowledge__kav articleVersion = articleService.findArticleVersionById(
                            syncData.ArticleVersionId__c
                        );
                        
                        // get all synced data for this article
                        List<ArticleSyncData__c> allSyncedDataForArticle = syncDataService.getSyncedArticles(
                            syncData.KnowledgeArticleId__c
                        );
                        
                        // get all cateorizations for this article in SF
                        List<CategoryService.Categorization> categorizations = getCategorizationsForArticle(
                            syncData.ArticleVersionId__c,
                            true
                        );
                        
                        // map article's sectionId and articleId from Zendesk
                        Map<Long, String> zendeskIds = new Map<Long, String>();
                        for (
                            ArticleSyncData__c syncDataForArticle : allSyncedDataForArticle
                        ) {
                            // map all except the one for the deleted section
                            if (
                                syncDataForArticle.ZendeskSectionId__c !=
                                sectionMapping.ZendeskSectionId__c
                            ) {
                                zendeskIds.put(
                                    Long.valueOf(syncDataForArticle.ZendeskSectionId__c),
                                    syncDataForArticle.ZendeskArticleId__c
                                );
                            }
                        }
                        
                        for (
                            CategoryService.Categorization categorization : categorizations
                        ) {
                            Long sectionId = categorization.sectionId;
                            
                            // check if some section present in SF is not synced in ZD, then this section is the one that replaced the deleted section
                            if (sectionId != null && !zendeskIds.containskey(sectionId)) {
                                if (articleVersionId != String.valueOf(articleVersion.Id)) {
                                    // // create article in section that replaced the deleted one
                                    // ArticleSyncData__c articleSyncData = articleService.createArticle(
                                    //   articleVersion,
                                    //   sectionId,
                                    //   categorization.userSegmentId
                                    // );
                                    
                                    // // addArticleSyncData for this new article synced
                                    // result.syncDataListToAdd.add(articleSyncData);
                                }
                            }
                        }
                    }
                }
            }
            else if (
                sectionsToUpdate.containsKey(String.valueOf(sectionMapping.ZendeskSectionId__c)) &&
                sectionMapping.SectionName__c != sectionsToUpdate.get(String.valueOf(sectionMapping.ZendeskSectionId__c)) &&
                sectionsToUpdate.get(String.valueOf(sectionMapping.ZendeskSectionId__c)) != null ) {
                    // delete SectionMapping with the same ZendeskSectionId if the unique name has been updated to avoid SectionMappings duplicates
                    result.sectionMappingsToDelete.add(sectionMapping);
                }
        }
        result.sectionMappingsToDelete.addAll(deleteSubSections(allCategorizations,sectionMappings,sectionMappingsToUpdate));
        return result;
    }
    
    public List<SectionMapping__c> deleteSubSections(List<Categorization> allCategorizations,
                                                     List<SectionMapping__c> sectionMappings,List<SectionMapping__c> sectionMappingsToUpdate){
        List<SectionMapping__c> deleteSecRecList = new List<SectionMapping__c>();
        // Get all external data categories unique sub sections names
        List<String> dataCategoriesSubSectionsNames = new List<String>();
        
        for (Categorization categorization : allCategorizations) {
            if(categorization.subSectionName != null){
                dataCategoriesSubSectionsNames.add(categorization.subSectionName);         
            }  
        }
        for (SectionMapping__c sectionMappingToUpdate : sectionMappingsToUpdate) {      
            if(sectionMappingToUpdate.ZendeskSubSectionId__c == '0'){
                dataCategoriesSubSectionsNames.add(String.valueOf(sectionMappingToUpdate.SectionName__c));
            }
        }
        for(SectionMapping__c sectionMapping : sectionMappings){
            
            if(!dataCategoriesSubSectionsNames.contains(sectionMapping.SubSectionName__c) && 
               sectionMapping.ZendeskSubSectionId__c != null && sectionMapping.ZendeskSubSectionId__c != '0'){
               
                   Boolean deleteOk = zendeskSectionAPI.deleteSection(
                       ZENDESK_LOCALE,
                       String.valueOf(sectionMapping.ZendeskSubSectionId__c)
                   );
                   if (deleteOk) {
                       // Add Sub sectionMapping to be deleted
                       deleteSecRecList.add(sectionMapping);
                   }
               }
        }
        return deleteSecRecList;
    }
    
    
    
    @testVisible
    private Long getCategoryId(
        String categoryLabel,
        List<ZendeskCategory> categories
    ) {
        
        for (ZendeskCategory category : categories) {
            if (category.name == categoryLabel) {
                return category.id;
            }
        }
        return null;
    }
    
    @testVisible
    private Long getSectionId(
        Long categoryId,
        String sectionLabel,
        List<ZendeskSection> sections
    ) {
        if (categoryId == null || sections == null) {
            return null;
        }
        
        for (ZendeskSection section : sections) {
            if (section.name == sectionLabel && section.category_id == categoryId) {
                return section.id;
            }
        }
        return null;
    }
    
    @testVisible
    private Long getUserSegmentId(
        String categoryLabel,
        List<ZendeskUserSegment> userSegments
    ) {
        Long userSegmentId = Long.valueOf(ADMINS_USER_SEGMENT_ID);
        if (userSegments != null) {
            for (ZendeskUserSegment userSegment : userSegments) {
                if (categoryLabel != null && categoryLabel.contains(userSegment.name)) {
                    userSegmentId = userSegment.id;
                }
            }
        }
        return userSegmentId;
    }
    
    @testVisible
    public List<Categorization> getAllCategorizations() {
        List<Categorization> result = new List<Categorization>();
        List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResult = dataCategoryDAO.describeCategoryStructureResult();
        try {
            //Getting data from the result
            for (
                DescribeDataCategoryGroupStructureResult singleResult : describeCategoryStructureResult
            ) {
                if (singleResult.getName() == EXTERNAL_CATEGORY_NAME) {
                    //Get the top level category
                    DataCategory[] topLevelCategories = singleResult.getTopCategories();
                    //Get first level categories
                    DataCategory[] firstLevelCategories = topLevelCategories[0]
                        .getChildCategories();
                    
                    for (DataCategory first : firstLevelCategories) {
                        DataCategory[] secondLevelCategory = first.getChildCategories();
                        
                        for (DataCategory second : secondLevelCategory) {
                            if (
                                first.getName() == PROFESSIONAL_CATEGORY_NAME ||
                                first.getName() == CUSTOMER_CATEGORY_NAME
                            ) {
                                Categorization categorization = new Categorization();
                                categorization.categoryLabel = first.getLabel();
                                categorization.categoryName = first.getName();
                                categorization.sectionLabel = second.getLabel();
                                categorization.sectionName = second.getName();
                                result.add(categorization);
                                
                                DataCategory[] thirdLevelCategory = second.getChildCategories();                                
                                for (DataCategory third : thirdLevelCategory) {   
                                    Categorization categorizationSub = new Categorization();
                                    categorizationSub.categoryLabel = first.getLabel();
                                    categorizationSub.categoryName = first.getName();
                                    categorizationSub.sectionLabel = second.getLabel();
                                    categorizationSub.sectionName = second.getName();
                                    categorizationSub.subSectionLabel = third.getLabel();
                                    categorizationSub.subSectionName = third.getName();  
                                    result.add(categorizationSub);               
                                }                               
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            throw new GPSystemException(GPSystemException.GET_CATEGORIZATIONS_FAIL);
        } 
        return result;
    }
    
    @testVisible
    public void reorderCategories() {
        List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResult = dataCategoryDAO.describeCategoryStructureResult();
        List<ZendeskCategory> categories = zendeskCategoryAPI.getCategories(
            ZENDESK_LOCALE
        );
        List<ZendeskSection> sections = zendeskSectionAPI.getSections(
            ZENDESK_LOCALE
        );
        Long position = 0;
        try {
            Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingRec = getSectionMappingsByName();
            Map<String, SectionMapping__c> mapOfSubSectionNameAndSectionMapingRec = getSubSectionMappingsByName();
            //Getting data from the result
            for (
                DescribeDataCategoryGroupStructureResult singleResult : describeCategoryStructureResult
            ) {
                //Get the top level category
                DataCategory[] topLevelCategories = singleResult.getTopCategories();
                //Get first level categories
                DataCategory[] firstLevelCategories = topLevelCategories[0]
                    .getChildCategories();
                
                for (DataCategory first : firstLevelCategories) {
                    DataCategory[] secondLevelCategory = first.getChildCategories();
                    
                    for (DataCategory second : secondLevelCategory) {
                        Long categoryId = getCategoryId(first.getLabel(), categories);                        
                        
                        // check if ZD section has already been mapped to SF
                        SectionMapping__c sectionMapping = mapOfSectionNameAndSectionMapingRec.containsKey(second.getName()) 
                            ? mapOfSectionNameAndSectionMapingRec.get(second.getName()) : null;
                        SectionMapping__c subSectionMappingRec = mapOfSubSectionNameAndSectionMapingRec.containsKey(second.getName()) 
                            ? mapOfSubSectionNameAndSectionMapingRec.get(second.getName()) : null;
                        Long sectionId = null;
                        if (sectionMapping != null) {
                            sectionId = Long.valueOf(sectionMapping.ZendeskSectionId__c);
                        } else {
                            sectionId = getSectionId(categoryId, second.getLabel(), sections);
                        }
                        if (sectionId != null && subSectionMappingRec == null) {
                            ZendeskSection section = new ZendeskSection();
                            section.id = sectionId;
                            section.position = position;
                            
                            zendeskSectionAPI.updateSection(ZENDESK_LOCALE, section);
                            
                            position++;
                        }
                        DataCategory[] thirdLevelCategory = second.getChildCategories();
                        Long subposition = 0;
                        for (DataCategory third : thirdLevelCategory) {   
                            // check if ZD sub section has already been mapped to SF
                            SectionMapping__c subSectionMapping = mapOfSubSectionNameAndSectionMapingRec.containsKey(third.getName()) 
                                ? mapOfSubSectionNameAndSectionMapingRec.get(third.getName()) : null;
                            SectionMapping__c sectionMappingRec = mapOfSectionNameAndSectionMapingRec.containsKey(third.getName()) 
                                ? mapOfSectionNameAndSectionMapingRec.get(third.getName()) : null;
                            Long subSectionId = null;
                            if (subSectionMapping != null) {
                                subSectionId = Long.valueOf(subSectionMapping.ZendeskSubSectionId__c);
                            } else {
                                subSectionId = getSectionId(categoryId, third.getLabel(), sections);
                            }
                            if (subSectionId != null && sectionMappingRec == null) {
                                ZendeskSection section = new ZendeskSection();
                                section.id = sectionId;
                                section.position = subposition;   
                                section.parent_section_id = subSectionId;                           
                                zendeskSectionAPI.updateSection(ZENDESK_LOCALE, section);                                
                                subposition++;
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            throw new GPSystemException(GPSystemException.REORDER_CATEGORIES_FAIL);
        }
    }
    
    public Boolean checkArticleCategories(Id articleVersionId) {
        
        logHelperInstance.addLog(
            'CategoryService',
            'checkArticleCategories',
            'Check Started. Article version ID: ' + articleVersionId
        );
        
        try {
            Knowledge__kav articleVersion = articleService.findArticleVersionById(
                articleVersionId
            );
            
            logHelperInstance.addLog(
                'CategoryService',
                'checkArticleCategories',
                'KnowledgeArticleId:' + articleVersion.KnowledgeArticleId
            );
            
            List<ArticleSyncData__c> syncDataList = syncDataService.getSyncedArticles(
                articleVersion.KnowledgeArticleId
            );
            
            List<CategoryService.Categorization> categorizations = getCategorizationsForArticle(
                articleVersionId,
                false
            );
            if (categorizations.size() == 0) {
                return false;
            }
            
            // map article's sectionId and articleId from Zendesk
            Map<Long, String> zendeskIds = new Map<Long, String>();
            for (ArticleSyncData__c syncData : syncDataList) {
                if (Long.valueOf(syncData.ZendeskArticleId__c) != 0) {
                    zendeskIds.put(
                        Long.valueOf(syncData.ZendeskSectionId__c),
                        syncData.ZendeskArticleId__c
                    );
                }
            }
            Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingRec = getSectionMappingsByName();
            Map<String, SectionMapping__c> mapOfSubSectionNameAndSectionMapingRec = getSubSectionMappingsByName();
            for (CategoryService.Categorization categorization : categorizations) {
                Long sectionId = categorization.sectionId;
                Long subSectionId = categorization.subSectionId;
                if (sectionId == null) {
                    // No corresponding Section was found on Zendesk for this Data Category
                    return false;
                }
                
                if (!zendeskIds.containskey(subSectionId) && subSectionId != null){
                    // Sub Section exists on Zendesk but the article isn't synced to that section
                    return false;
                }
                else if (!zendeskIds.containskey(sectionId) && subSectionId == null) {
                    // Section exists on Zendesk but the article isn't synced to that section
                    return false;
                }
                
                SectionMapping__c sectionMapping;
                if(subSectionId == null){
                    sectionMapping = mapOfSectionNameAndSectionMapingRec.containsKey(categorization.sectionName) 
                        ? mapOfSectionNameAndSectionMapingRec.get(categorization.sectionName) : null;
                }
                else if(subSectionId != null){
                    sectionMapping = mapOfSubSectionNameAndSectionMapingRec.containsKey(categorization.subSectionName) 
                        ? mapOfSubSectionNameAndSectionMapingRec.get(categorization.subSectionName) : null;
                }                                 
                if (
                    sectionMapping == null ||
                    categorization.categoryName != sectionMapping.CategoryName__c
                ) {
                    return false;
                }
                
                zendeskIds.remove(sectionId);
                zendeskIds.remove(subSectionId);
            }
            if (zendeskIds.size() > 0) {
                // Some sections are not present anymore on Salesforce
                return false;
            }
            return true;
        } catch (Exception e) {
            logHelperInstance.addLog(
                'CategoryService',
                'checkArticleCategories',
                'Exception' + e.getMessage()
            );
            
            throw e;
        }
    }
    
    public Boolean articleHasExternalCategories(Id articleVersionId) {
        List<Knowledge__DataCategorySelection> dataCategories = dataCategoryDAO.findDataCategoriesByArticleId(
            articleVersionId
        );
        
        for (Knowledge__DataCategorySelection dataCategory : dataCategories) {
            if (dataCategory.DataCategoryGroupName == EXTERNAL_CATEGORY_NAME) {
                return true;
            }
        }
        
        return false;
    }
}