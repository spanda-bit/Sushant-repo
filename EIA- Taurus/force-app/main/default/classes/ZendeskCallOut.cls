/*******************************************************************************************
* @Name         ZendeskCallOut 
* @Author       Yuvraj 
* @Date         05/05/2023
* @Description  This class callout zendesk tool to get responce and store in the salesforce.
*********************************************************************************************/
public class ZendeskCallOut {
    public static Integer MAX_COUNT_CALLOUT = 1;
    public static Integer COUNTER_CALLOUT = 1;
    public static String AUTH_TOKEN;
    public static List<User_Segment__c> upsertUserSegLst = new List<User_Segment__c>();
    
    /**************************************************************************************
    * This method do callout zendesk return nexturl if any.
    **************************************************************************************/ 
    public static String doCallOut(String endPointUrl ,String authToken, Integer maxCount){
        try{
            MAX_COUNT_CALLOUT = maxCount != null ? maxCount : MAX_COUNT_CALLOUT;
            AUTH_TOKEN = authToken;
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endPointUrl);
            req.setMethod('GET');     
            req.setHeader('Authorization', 'Basic '+AUTH_TOKEN);
            req.setHeader('Accept','application/json');
            Http http = new Http();            
            HTTPResponse res = http.send(req);        
            if(res.getStatusCode() == 200){
                return upsertUserSegmentRecs(res);
            }
        }catch(CallOutException ex){ 
            System.debug('ERROR:' + ex.getMessage()+'\n'+ ex.getStackTraceString());
        }
        return null;
    }
    
     /**************************************************************************************
    * This method to get response to store in the User_Segment__c object in the salesforce.
    **************************************************************************************/ 
    public static String upsertUserSegmentRecs(HTTPResponse res){
        Map<String,object> deserializedResponse = (Map<String,object>) JSON.deserializeUntyped(res.getBody());
        List<User_Segment__c> upsertUserSegLst = new List<User_Segment__c>();
        if(deserializedResponse.containsKey('user_segments')){
            for(object instance : (List<Object>)deserializedResponse.get('user_segments')){
                Map<String,object> userSegments = (Map<String,object>)instance;
                User_Segment__c usrSegRec = new User_Segment__c();
                usrSegRec.External_Id__c = String.valueOf(userSegments.get('id'));
                usrSegRec.User_Type__c = (String)userSegments.get('user_type');
                usrSegRec.Group_Ids__c = listStrToStr(listObjConvertLstStr((List<object>)userSegments.get('group_ids')));
                usrSegRec.Organization_Ids__c = listStrToStr(listObjConvertLstStr((List<object>)userSegments.get('organization_ids')));                
                usrSegRec.Tags__c = listStrToStr(listObjConvertLstStr((List<object>)userSegments.get('tags')));
                usrSegRec.Or_Tags__c = listStrToStr(listObjConvertLstStr((List<object>)userSegments.get('or_tags')));
                usrSegRec.Created_At__c = (String)userSegments.get('created_at');
                usrSegRec.Updated_At__c = (String)userSegments.get('updated_at');
                usrSegRec.Built_In__c = (Boolean)userSegments.get('built_in');                
                usrSegRec.Added_User_Ids__c = listStrToStr(listObjConvertLstStr((List<object>)userSegments.get('added_user_ids')));
                usrSegRec.Name = ((String)userSegments.get('name')).substring(0, Math.min(79, ((String)userSegments.get('name')).length()));
                upsertUserSegLst.add(usrSegRec);
            }
        }
        
        if(deserializedResponse.containsKey('next_page')){
            String nextPageUrl = (String)deserializedResponse.get('next_page');
            if(COUNTER_CALLOUT < MAX_COUNT_CALLOUT && String.isNotEmpty(nextPageUrl)){
                COUNTER_CALLOUT++;
                doCallOut(nextPageUrl,AUTH_TOKEN,MAX_COUNT_CALLOUT);
            }
        }
        
        // Upsert User Segment Record 
        if(!upsertUserSegLst.isEmpty()){
            upsert upsertUserSegLst External_Id__c;
            if(deserializedResponse.containsKey('next_page')){                 
                return (String)deserializedResponse.get('next_page');
            }
        }
        return null;
    }
    
    private static List<String> listObjConvertLstStr(List<object> objs){
        List<String> returnStrList = new List<String> ();  
        for(Object a: objs){
            returnStrList.add(String.valueOf(a));
        }
        return returnStrList;
    }
    
    private static String listStrToStr(List<String> sList){
        return (!sList.isEmpty() ? string.join(sList,',') : '');        
    }
}