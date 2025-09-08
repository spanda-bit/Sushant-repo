public class SectionMappingDAO {
    @testVisible
    private static LogHelper logHelperInstance = new LogHelper();
    
    public SectionMapping__c findSectionMappingByName(String sectionName) {
        List<SectionMapping__c> dataList = [
            SELECT
            Id,
            SectionName__c,
            ZendeskSectionId__c,
            SectionLabel__c,
            CategoryName__c,
            ZendeskCategoryId__c
            FROM SectionMapping__c
            WHERE SectionName__c = :sectionName
        ];
        if (dataList.size() > 0) {
            return dataList.get(0);
        } else {
            return null;
        }
    }
    
    // upsert section mapping
    public void upsertSectionMapping(SectionMapping__c section,Map<String, SectionMapping__c> mapOfSectionNameAndSectionMapingRec, Map<String, SectionMapping__c> mapOfSubSectionNameAndSectionMapingRec) {
        logHelperInstance.addLog(
            'SectionMappingDAO',
            'upsertSectionMapping',
            'Upsert Section Mapping ' +
            section.SectionName__c +
            '    ' +
            section.ZendeskSectionId__c
        );
        
        SectionMapping__c sectionResult;
        if(section.SubSectionName__c != null){
            sectionResult = mapOfSubSectionNameAndSectionMapingRec.containsKey(section.SubSectionName__c) 
                ? mapOfSubSectionNameAndSectionMapingRec.get(section.SubSectionName__c) : null;
        }else{
            sectionResult = mapOfSectionNameAndSectionMapingRec.containsKey(section.SectionName__c) 
                ? mapOfSectionNameAndSectionMapingRec.get(section.SectionName__c) : null;
        }
        if (sectionResult == null && section.Id == null) {
            insert section;
        } else {
            if(section.Id != null){
                SectionMapping__c sectionRec = new SectionMapping__c();
                sectionRec.Id = section.Id;
                sectionRec.ZendeskSectionId__c = section.ZendeskSectionId__c;
                sectionRec.SectionLabel__c = section.SectionLabel__c;
                sectionRec.SubSectionLabel__c = section.SubSectionLabel__c;
                sectionRec.SectionName__c = section.SectionName__c;
                sectionRec.SubSectionName__c = section.SubSectionName__c;
                sectionRec.ZendeskCategoryId__c = section.ZendeskCategoryId__c;
                sectionRec.ZendeskSubSectionId__c = section.ZendeskSubSectionId__c;
                sectionRec.CategoryName__c = section.CategoryName__c;
                update sectionRec;
            }else{            
                sectionResult.ZendeskSectionId__c = section.ZendeskSectionId__c;
                sectionResult.SectionLabel__c = section.SectionLabel__c;
                sectionResult.SubSectionLabel__c = section.SubSectionLabel__c;
                sectionResult.SectionName__c = section.SectionName__c;
                sectionResult.SubSectionName__c = section.SubSectionName__c;
                sectionResult.ZendeskCategoryId__c = section.ZendeskCategoryId__c;
                sectionResult.ZendeskSubSectionId__c = section.ZendeskSubSectionId__c;
                sectionResult.CategoryName__c = section.CategoryName__c;
                update sectionResult;
            }            
        }
    }
    
    public void deleteSectionMapping(SectionMapping__c section) {
        
        SectionMapping__c sectionDelete = [ 
            SELECT Id
            FROM SectionMapping__c
            WHERE Id = :section.Id AND SectionName__c = :section.SectionName__c
            LIMIT 1
        ];
        delete sectionDelete;
    }
    
    public List<SectionMapping__c> getAllSectionMappings() {
        List<SectionMapping__c> dataList = [
            SELECT
            Id,
            SectionName__c,
            SectionLabel__c,
            ZendeskSectionId__c,
            CategoryName__c,
            ZendeskCategoryId__c,
            SubSectionLabel__c, 
            SubSectionName__c,
            ZendeskSubSectionId__c
            FROM SectionMapping__c
        ];
        return dataList;
    }
}