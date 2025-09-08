public without sharing class IntercomSectionMappingDAO {
    public IntercomSectionMapping__c findSectionMappingByName(
        String sectionName
    ) {
        List<IntercomSectionMapping__c> dataList = [
            SELECT
            Id,
            SectionName__c,
            SectionLabel__c,
            IntercomSectionId__c,
            CategoryName__c,
            IntercomCollectionId__c,
            SubSectionLabel__c, 
            SubSectionName__c, 
            IntercomSubSectionId__c
            FROM IntercomSectionMapping__c
            WHERE SectionName__c = :sectionName
            AND SubSectionName__c = null
        ];
        if (dataList.size() > 0) {
            return dataList.get(0);
        } else {
            return null;
        }
    }
    
    public IntercomSectionMapping__c findSubSectionMappingByName(
        String subSectionName
    ) {
        List<IntercomSectionMapping__c> dataList = [
            SELECT
            Id,
            SectionName__c,
            SectionLabel__c,
            IntercomSectionId__c,
            CategoryName__c,
            IntercomCollectionId__c,
            SubSectionLabel__c, 
            SubSectionName__c, 
            IntercomSubSectionId__c
            FROM IntercomSectionMapping__c
            WHERE SubSectionName__c = :subSectionName
        ];
        if (dataList.size() > 0) {
            return dataList.get(0);
        } else {
            return null;
        }
    }
    
    public List<IntercomSectionMapping__c> getAllSectionMappings() {
        List<IntercomSectionMapping__c> dataList = [
            SELECT
            Id,
            SectionName__c,
            SectionLabel__c,
            IntercomSectionId__c,
            CategoryName__c,
            IntercomCollectionId__c,
            SubSectionLabel__c, 
            SubSectionName__c, 
            IntercomSubSectionId__c 
            FROM IntercomSectionMapping__c
        ];
        return dataList;
    }
    
    public void upsertSectionMapping(IntercomSectionMapping__c section) {
        IntercomSectionMapping__c sectionResult; 
        
        if(section.SubSectionName__c != null){
            sectionResult = findSubSectionMappingByName(section.SubSectionName__c);
        }
        else{
            sectionResult = findSectionMappingByName(section.SectionName__c);
        }
        if (sectionResult == null && section.Id == null) {
            insert section;
        } else {
            if(section.Id != null){
                IntercomSectionMapping__c sectionRec = new IntercomSectionMapping__c(
                    Id = section.Id,
                    IntercomSectionId__c = section.IntercomSectionId__c,
                    IntercomSubSectionId__c = section.IntercomSubSectionId__c,
                    SectionLabel__c = section.SectionLabel__c,
                    SectionName__c = section.SectionName__c,
                    SubSectionLabel__c = section.SubSectionLabel__c,
                    SubSectionName__c = section.SubSectionName__c,
                    IntercomCollectionId__c = section.IntercomCollectionId__c,
                    CategoryName__c = section.CategoryName__c);
                update sectionRec;
            }
            else{
                sectionResult.IntercomSectionId__c = section.IntercomSectionId__c;
                sectionResult.IntercomSubSectionId__c = section.IntercomSubSectionId__c;
                sectionResult.SectionLabel__c = section.SectionLabel__c;
                sectionResult.SectionName__c = section.SectionName__c;
                sectionResult.SubSectionLabel__c = section.SubSectionLabel__c;
                sectionResult.SubSectionName__c = section.SubSectionName__c;
                sectionResult.IntercomCollectionId__c = section.IntercomCollectionId__c;
                sectionResult.CategoryName__c = section.CategoryName__c;
                update sectionResult;
            }
        }
    }
    
    public void deleteSectionMapping(IntercomSectionMapping__c section) {
        IntercomSectionMapping__c sectionDelete = [
            SELECT Id
            FROM IntercomSectionMapping__c
            WHERE Id = :section.Id AND SectionName__c = :section.SectionName__c
            LIMIT 1
        ];
        delete sectionDelete;
    }
}