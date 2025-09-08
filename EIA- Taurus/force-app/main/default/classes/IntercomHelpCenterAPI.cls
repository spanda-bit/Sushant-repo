public with sharing class IntercomHelpCenterAPI extends IntercomAPI {
    static final String HELP_CENTER_URL = '/help_center';
    static final String COLLECTIONS_URL = HELP_CENTER_URL + '/collections';
   // static final String SECTIONS_URL = HELP_CENTER_URL + '/sections';
    static final String CLASS_NAME = IntercomHelpCenterAPI.class.getName();
    
    public IntercomHelpCenterAPI(String accessToken) {
        super(accessToken);
    }
    
    public IntercomHelpCenterAPI() {
    }
    
    public List<IntercomCollection> listAllCollections() {
        GetIntercomCollectionsResponse getCollectionsResponse = new GetIntercomCollectionsResponse();
        List<IntercomCollection> collections = new List<IntercomCollection>();
        Integer pageNumber = 0;
        
        do {
            pageNumber++;
            HttpResponse response = httpGet(COLLECTIONS_URL + '?page=' + pageNumber);
            logApiResponse(response, 'listAllCollections');
            if (response.getStatusCode() != 200) {
                throw new GPSystemException(GPSystemException.INTERCOM_GET_COLLECTIONS_FAIL);
            }
            
            getCollectionsResponse = (GetIntercomCollectionsResponse) JSON.deserialize(
                response.getBody(),
                GetIntercomCollectionsResponse.class
            );
            
            collections.addAll(getCollectionsResponse.data);
        } while (getCollectionsResponse.pages.next != null);
        
        return collections;
    }
    
   /* public List<IntercomSection> listAllSections() {
        GetIntercomSectionsResponse getSectionsResponse = new GetIntercomSectionsResponse();
        List<IntercomSection> sections = new List<IntercomSection>();
        Integer pageNumber = 0;
        
        do {
            pageNumber++;
            HttpResponse response = httpGet(SECTIONS_URL + '?page=' + pageNumber);
            logApiResponse(response, 'listAllSections');
            
            if (response.getStatusCode() != 200) {
                throw new GPSystemException(
                    GPSystemException.INTERCOM_GET_SECTIONS_FAIL
                );
            }
            
            getSectionsResponse = (GetIntercomSectionsResponse) JSON.deserialize(
                response.getBody(),
                GetIntercomSectionsResponse.class
            );
            
            sections.addAll(getSectionsResponse.data);
        } while (getSectionsResponse.pages.next != null);
        
        return sections;
    }*/
    
    public IntercomSection createSection(String name, String parentId) {
        IntercomInsertSectionRequest request = new IntercomInsertSectionRequest();
        request.name = name;
        request.parent_id = parentId;
        String requestBody = JSON.serialize(request, true);
        HttpResponse response = httpPost(COLLECTIONS_URL, requestBody);
        if (response.getStatusCode() != 200) {        
            logApiResponse(response, 'createSection');
            throw new GPSystemException(GPSystemException.INTERCOM_INSERT_SECTIONS_FAIL);
        }
        
        return (IntercomSection) JSON.deserialize(
            response.getBody(),
            IntercomSection.class
        );
    }
    
    public IntercomSection updateSection(
        String id,
        String name,
        String parentId
    ) {
        IntercomUpdateSectionRequest request = new IntercomUpdateSectionRequest();
        request.name = name;
        request.parent_id = parentId;
        String requestBody = JSON.serialize(request, true);
        HttpResponse response = httpPut(COLLECTIONS_URL + '/' + id, requestBody);
        if (response.getStatusCode() != 200) {
            logApiResponse(response, 'updateSection');
            throw new GPSystemException(GPSystemException.INTERCOM_UPDATE_SECTIONS_FAIL);
        }
        
        return (IntercomSection) JSON.deserialize(
            response.getBody(),
            IntercomSection.class
        );
    }
    
    public DeleteIntercomSectionResponse deleteSection(String id) {
        HttpResponse response = httpDelete(COLLECTIONS_URL + '/' + id);
        if (response.getStatusCode() != 200) {
            logApiResponse(response, 'deleteSection');
            throw new GPSystemException(GPSystemException.INTERCOM_DELETE_SECTIONS_FAIL);
        }
        
        return (DeleteIntercomSectionResponse) JSON.deserialize(
            response.getBody(),
            DeleteIntercomSectionResponse.class
        );
    }
    
    private void logApiResponse(HttpResponse response, String methodName) {
        logApiResponse(response, CLASS_NAME, methodName);
    }
}