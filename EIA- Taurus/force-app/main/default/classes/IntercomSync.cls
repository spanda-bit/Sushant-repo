public with sharing virtual class IntercomSync {
    @testVisible
    protected LogHelper logHelperInstance = new LogHelper();
    
    @testVisible
    protected SideEffectFactory sideEffectFactory = new SideEffectFactory();
    
    @testVisible
    protected EventHelper eventHelper = new EventHelper();
    
    public IntercomSync() {
    }
    
    protected String resolveIntercomSectionId(
        String categoryLabel,
        String sectionLabel,
        String subSectionLabel,
        List<IntercomCollection> intercomCollections
    ) {
        String collectionId = getIntercomCollectionId(
            intercomCollections,
            categoryLabel
        );
        
        String sectionId = getIntercomSectionId(
            intercomCollections,
            collectionId,
            sectionLabel
        );
        if(subSectionLabel != null){
            sectionId = getIntercomSectionId(
                            intercomCollections,
                            sectionId,
                            subSectionLabel
                        );
        }
        
        logHelperInstance.addLog(
            'IntercomSync',
            'resolveIntercomSectionId',
            'SectionId: ' + sectionId
        );
        
        return sectionId;
    }
    
    protected String getIntercomCollectionId(
        List<IntercomCollection> intercomCollections,
        String label
    ) {
        String collectionId;
        for (IntercomCollection intercomCollection : intercomCollections) {
            if (intercomCollection.name == label) {
                collectionId = intercomCollection.id;
                break;
            }
        }
        logHelperInstance.addLog(
            'IntercomSync',
            'getIntercomCollectionId',
            'CollectionId: ' + collectionId
        );
        return collectionId;
    }
    
    protected String getIntercomSectionId(
        List<IntercomCollection> intercomSections,
        String collectionId,
        String sectionLabel
    ) {
        
        if (collectionId == null || intercomSections == null) {
            return null;
        }
        for (IntercomCollection intercomSection : intercomSections) {
            if (
                intercomSection.name == sectionLabel &&
                intercomSection.parent_id == collectionId
            ) {
                return intercomSection.id;
            }
        }
        return null;
    }
}