public with sharing class IntercomSectionService {
    @testVisible
    private IntercomHelpCenterAPI helpCenterAPI = new IntercomHelpCenterAPI();
    
    @testVisible
    private LogHelper logHelperInstance = new LogHelper();
    
    public IntercomSectionService() {
    }
    
    public void authenticate() {
        helpCenterAPI.setAccessToken();
    }
    
    /*public List<IntercomSection> getSections() {
    return helpCenterAPI.listAllSections();
    }*/
    
    public IntercomSection createSection(String name, String parentId) {
        logHelperInstance.addLog(
            'IntercomSectionService',
            'updateSection',
            'name: ' +
            name +
            ' parentId: ' +
            parentId
        );
        
        return helpCenterAPI.createSection(name, parentId);
    }
    
    public IntercomSection updateSection(
        String id,
        String name,
        String parentId
    ) {
        logHelperInstance.addLog(
            'IntercomSectionService',
            'updateSection',
            'id: ' +
            id +
            ' name: ' +
            name +
            ' parentId: ' +
            parentId
        );
        
        return helpCenterAPI.updateSection(id, name, parentId);
    }
    
    public DeleteIntercomSectionResponse deleteSection(String id) {
        logHelperInstance.addLog(
            'IntercomSectionService',
            'deleteSection',
            'id: ' + id
        );
        
        return helpCenterAPI.deleteSection(id);
    }
    
    public Boolean sectionExistsInIntercom(
        List<IntercomCollection> intercomSections,
        String id
    ) {
        for (IntercomCollection section : intercomSections) {
            if (section.id == id) {
                return true;
            }
        }
        
        return false;
    }
}