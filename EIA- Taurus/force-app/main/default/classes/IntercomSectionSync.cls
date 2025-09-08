public with sharing class IntercomSectionSync extends IntercomSync {
    @testVisible
    private IntercomCollectionService intercomCollectionService;
    
    @testVisible
    private IntercomSectionService intercomSectionService;
    
    @testVisible
    private IntercomArticleService intercomArticleService;
    
    @testVisible
    private IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
    
    @testVisible
    private IntercomSectionMappingDAO intercomSectionMappingDAO = new IntercomSectionMappingDAO();
    
    public IntercomSectionSync() {
    }
    
    public IntercomSectionSync(
        IntercomCollectionService intercomCollectionService,
        IntercomSectionService intercomSectionService,
        IntercomArticleService intercomArticleService
    ) {
        this.intercomCollectionService = intercomCollectionService;
        this.intercomSectionService = intercomSectionService;
        this.intercomArticleService = intercomArticleService;
    }
    
    @testVisible
    public class UpdateSectionsResponse {
        public Boolean success;
        public List<SideEffect> sideEffects;
        
        public UpdateSectionsResponse() {
            success = true;
            sideEffects = new List<SideEffect>();
        }
    }
    
    @testVisible
    public UpdateSectionsResponse updateSections(
        List<SalesForceService.Categorization> salesForceCategorizations,
        Knowledge__kav articleVersion
    ) {
        // Get section mappings - state
        List<IntercomSectionMapping__c> sectionMappings = intercomSectionMappingDAO.getAllSectionMappings();
        
        // Get all intercom collections
        List<IntercomCollection> intercomCollections = intercomCollectionService.getCollections();
        
        // Get all intercom sections
        //List<IntercomSection> intercomSections = intercomSectionService.getSections();
        
        List<SideEffect> dmlSideEffects = new List<SideEffect>();
        UpdateSectionsResponse updateSectionsResponse = new UpdateSectionsResponse();
        Boolean previouslyMapped;
        
        try {
            dmlSideEffects.addAll(
                deleteSections(salesForceCategorizations, sectionMappings)
            );
            Map<String, IntercomSectionMapping__c> mapOfSectionNameAndSectionMapingRec = intercomSyncDataService.getIntercomSectionMappingsByName();
            Map<String, IntercomSectionMapping__c> mapOfSubSectionNameAndSectionMapingRec = intercomSyncDataService.getIntercomSubSectionMappingsByName();
            Map<String, String> mapOfSectionNameAndParentId = new Map<String, String>();
            for (
                SalesForceService.Categorization categorization : salesForceCategorizations
            ) {
                logHelperInstance.addLog(
                    'IntercomSectionSync',
                    'updateSections',
                    'Category: ' +
                    categorization.categoryLabel +
                    ' Section: ' +
                    categorization.sectionLabel
                );
                previouslyMapped = false;
                for (IntercomSectionMapping__c sectionMapping : sectionMappings) {
                    
                    if (sectionMapping.SectionName__c == categorization.sectionName && categorization.subSectionName == null) {
                        previouslyMapped = true;
                        // Determine if previously mapped section requires label update
                        if (sectionMapping.SectionLabel__c != categorization.sectionLabel) {
                            IntercomSection section = intercomSectionService.updateSection(
                                sectionMapping.IntercomSectionId__c,
                                categorization.sectionLabel,
                                null
                            );
                            
                            if (section != null) {                                
                                sectionMapping.SectionLabel__c = categorization.sectionLabel;
                                dmlSideEffects.add(
                                    sideEffectFactory.getSideEffect(
                                        Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT,
                                        intercomSectionMappingDAO,
                                        sectionMapping
                                    )
                                );
                            }
                        }
                        
                        // If the section has been attached to a different parent
                        if (sectionMapping.CategoryName__c != categorization.categoryName) {
                            // Note: Presumption that PROF and CUST collections already exist by name in Intercom - match ZD
                            String intercomCollectionId = getIntercomCollectionId(
                                intercomCollections,
                                categorization.categoryLabel
                            );
                            // TODO: Intercom API returning 200 but entity not updating???
                            IntercomSection section = intercomSectionService.updateSection(
                                sectionMapping.IntercomSectionId__c,
                                null,
                                intercomCollectionId
                            );
                            
                            if (section != null) {
                                sectionMapping.CategoryName__c = categorization.categoryName;
                                sectionMapping.IntercomCollectionId__c = intercomCollectionId;
                                dmlSideEffects.add(
                                    sideEffectFactory.getSideEffect(
                                        Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT,
                                        intercomSectionMappingDAO,
                                        sectionMapping
                                    )
                                );
                            }
                        }
                        // TODO: Is anything required of articles previously synced to this section?
                        break;                        
                    }                    
                    else if(categorization.subSectionName != null && sectionMapping.SubSectionName__c == categorization.subSectionName){
                        previouslyMapped = true;
                        // Determine if previously mapped sub section requires label update
                        if (sectionMapping.SubSectionLabel__c != categorization.subSectionLabel) {
                            IntercomSection subsection = intercomSectionService.updateSection(
                                sectionMapping.IntercomSubSectionId__c,
                                categorization.subSectionLabel,
                                sectionMapping.IntercomSectionId__c
                            );
                            
                            if (subsection != null) {
                                sectionMapping.SubSectionLabel__c = categorization.subSectionLabel;
                                dmlSideEffects.add(
                                    sideEffectFactory.getSideEffect(
                                        Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT,
                                        intercomSectionMappingDAO,
                                        sectionMapping
                                    )
                                );
                            }
                        }   
                        // TODO: Is anything required of articles previously synced to this section?
                        break;
                    }
                    // Move Section to Sub Section in Intercom
                    if(categorization.subSectionName != null && sectionMapping.SectionName__c == categorization.subSectionName){                       
                        IntercomSectionMapping__c sectionMappingRec =  mapOfSectionNameAndSectionMapingRec.containsKey(categorization.sectionName) 
                            ? mapOfSectionNameAndSectionMapingRec.get(categorization.sectionName) : null;
                        previouslyMapped = true;
                        IntercomSection section = intercomSectionService.updateSection(
                            sectionMapping.IntercomSectionId__c,
                            sectionMapping.SectionLabel__c,
                            sectionMappingRec.IntercomSectionId__c
                        );
                        if (section != null) {     
                            sectionMapping.Id = sectionMapping.Id;  
                            sectionMapping = SetSectionMapping(sectionMapping,categorization.sectionLabel,categorization.sectionName,
                                                               categorization.subSectionLabel,categorization.subSectionName,section.parent_id);
                            sectionMapping.IntercomSubSectionId__c = section.id;
                            dmlSideEffects.add(sideEffectFactory.getSideEffect(Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT,
                                                                               intercomSectionMappingDAO,sectionMapping));
                        }
                        break;
                    }
                    // Move Sub Section to Section in Intercom
                    if (sectionMapping.SubSectionName__c == categorization.sectionName && categorization.subSectionName == null) {
                        previouslyMapped = true;
                        IntercomSectionMapping__c sectionMappingRec =  mapOfSubSectionNameAndSectionMapingRec.containsKey(categorization.sectionName) 
                            ? mapOfSubSectionNameAndSectionMapingRec.get(categorization.sectionName) : null;
                        String intercomCollectionId = getIntercomCollectionId(intercomCollections,categorization.categoryLabel);
                        IntercomSection section = intercomSectionService.updateSection(
                            sectionMappingRec.IntercomSubSectionId__c,
                            categorization.sectionLabel,
                            intercomCollectionId
                        );
                        
                        if (section != null) {     
                            sectionMapping.Id = sectionMapping.Id;                            
                            sectionMapping = SetSectionMapping(sectionMapping,categorization.sectionLabel,categorization.sectionName,
                                                               categorization.subSectionLabel,categorization.subSectionName,section.id);
                            sectionMapping.IntercomSubSectionId__c = '';
                            sectionMapping.IntercomCollectionId__c = section.parent_id;
                            dmlSideEffects.add(sideEffectFactory.getSideEffect(Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT,
                                                                               intercomSectionMappingDAO,sectionMapping));
                        }
                        break;
                    }
                }
                
                if (!previouslyMapped) {
                    String collectionId;
                    String intercomSectionId;
                    String intercomSubSectionId;
                    Boolean existsInIntercom = false;
                    
                    collectionId = getIntercomCollectionId(
                        intercomCollections,
                        categorization.categoryLabel
                    );
                    for (IntercomCollection intercomSection : intercomCollections) {                       
                        // If categorization does exist in Intercom
                        if (intercomSection.name == categorization.sectionLabel
                            && intercomSection.parent_id == collectionId && categorization.subSectionLabel == null)
                        {
                            existsInIntercom = true;
                            intercomSectionId = String.valueOf(intercomSection.id);
                            if(!mapOfSectionNameAndParentId.containskey(categorization.sectionName)){
                                mapOfSectionNameAndParentId.put(categorization.sectionName,intercomSection.id);
                            }
                            break;
                        }
                        if (categorization.subSectionLabel != null && intercomSection.name == categorization.subSectionLabel
                            &&(mapOfSectionNameAndParentId.containsKey(categorization.sectionName) 
                               && intercomSection.parent_id == mapOfSectionNameAndParentId.get(categorization.sectionName)))
                        {
                            existsInIntercom = true;
                            intercomSectionId = String.valueOf(intercomSection.parent_id);
                            intercomSubSectionId = String.valueOf(intercomSection.id);
                            break;
                        }
                    }
                    
                    // Only if the collection exists - matching ZD implementation
                    if (collectionId != null) {
                        IntercomSectionMapping__c sectionMapping = new IntercomSectionMapping__c();
                        sectionMapping.SectionName__c = categorization.sectionName;
                        sectionMapping.SectionLabel__c = categorization.sectionLabel;                       
                        sectionMapping.CategoryName__c = categorization.categoryName;
                        sectionMapping.SubSectionName__c = categorization.subSectionName;
                        sectionMapping.SubSectionLabel__c = categorization.subSectionLabel;
                        sectionMapping.IntercomCollectionId__c = collectionId;
                        if (existsInIntercom) {
                            // Map this section
                            sectionMapping.IntercomSectionId__c = intercomSectionId;
                            sectionMapping.IntercomSubSectionId__c = intercomSubSectionId;
                            dmlSideEffects.add(
                                sideEffectFactory.getSideEffect(
                                    Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT,
                                    intercomSectionMappingDAO,
                                    sectionMapping
                                )
                            );
                        } else { 
                            // Create and map this section
                            IntercomSection section;
                            if(sectionMapping.SubSectionName__c != null){
                                section = intercomSectionService.createSection(
                                    sectionMapping.SubSectionLabel__c,
                                    mapOfSectionNameAndSectionMapingRec.get(categorization.sectionName).IntercomSectionId__c
                                ); 
                            }else{
                                section = intercomSectionService.createSection(
                                    sectionMapping.SectionLabel__c,
                                    collectionId
                                );
                            }                           
                            if (section != null) {
                                if(sectionMapping.SubSectionName__c != null){                                    
                                    sectionMapping.IntercomSectionId__c = section.parent_id;
                                    sectionMapping.IntercomSubSectionId__c = section.id;
                                }else{
                                    sectionMapping.IntercomSectionId__c = section.id;
                                }
                                dmlSideEffects.add(
                                    sideEffectFactory.getSideEffect(
                                        Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT,
                                        intercomSectionMappingDAO,
                                        sectionMapping
                                    )
                                );
                            }
                        }
                    }
                }
            }
            
            updateSectionsResponse.success = true;
            updateSectionsResponse.sideEffects = dmlSideEffects;
            return updateSectionsResponse;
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
                articleVersion.Id,
                null,
                Enums.FinishEventType.ABORT,
                Enums.EventSource.INTERCOM.name()
            );
            
            updateSectionsResponse.success = false;
            updateSectionsResponse.sideEffects = dmlSideEffects;
            return updateSectionsResponse;
        }
    }
    
    @testVisible
    private List<SideEffect> deleteSections(
        List<SalesForceService.Categorization> salesForceCategorizations,
        List<IntercomSectionMapping__c> sectionMappings
    ) {
        List<SideEffect> dmlSideEffects = new List<SideEffect>();
        List<String> salesForceSectionNames = new List<String>();
        for (SalesForceService.Categorization categorization : salesForceCategorizations){ 
            if(categorization.subSectionName != null){
                salesForceSectionNames.add(categorization.subSectionName);
            }else{
                salesForceSectionNames.add(categorization.sectionName);  
            }            
        }
        for (IntercomSectionMapping__c sectionMapping : sectionMappings) {           
            Boolean sectionDeleted = false;
            if(sectionMapping.SubSectionName__c != null && !salesForceSectionNames.contains(sectionMapping.SubSectionName__c)){
                sectionDeleted =  intercomSectionService.deleteSection(sectionMapping.IntercomSubSectionId__c).deleted;                    
            }else if(!salesForceSectionNames.contains(sectionMapping.SectionName__c)){
                sectionDeleted =  intercomSectionService.deleteSection(sectionMapping.IntercomSectionId__c).deleted;
            }
            
            if (sectionDeleted) {
                dmlSideEffects.add(
                    sideEffectFactory.getSideEffect(
                        Enums.SideEffectType.INTERCOM_STATE_SECTION_DELETE,
                        intercomSectionMappingDAO,
                        sectionMapping
                    )
                );
                
                List<IntercomArticleSyncData__c> articleSyncDataForSection = intercomSyncDataService.findSyncDataBySection(
                    sectionMapping.IntercomSectionId__c
                );
                
                for (
                    IntercomArticleSyncData__c articleSyncData : articleSyncDataForSection
                ) {
                    // Delete article
                    Boolean articleDeleted = intercomArticleService.archiveArticle(
                        articleSyncData.IntercomArticleId__c
                    ).deleted;
                    
                    // Delete state
                    if (articleDeleted) {
                        articleSyncData.IntercomArchived__c = true;
                        articleSyncData.LastSync__C = Datetime.now();
                        dmlSideEffects.add(
                            sideEffectFactory.getSideEffect(
                                Enums.SideEffectType.INTERCOM_STATE_ARTICLE_DELETE,
                                articleSyncData
                            )
                        );
                    }
                }
            }
        }
        return dmlSideEffects;
    }
    
    public static IntercomSectionMapping__c SetSectionMapping(IntercomSectionMapping__c sectionMapping,String sectionLabel,String sectionName,
                                                              String subSectionLabel,String subSectionName,String sectionId)
    {
        sectionMapping.SectionLabel__c = sectionLabel;
        sectionMapping.SectionName__c = sectionName;
        sectionMapping.SubSectionLabel__c = subSectionLabel;
        sectionMapping.SubSectionName__c = subSectionName;
        sectionMapping.IntercomSectionId__c = sectionId;        
        return sectionMapping;                                               
    }
}