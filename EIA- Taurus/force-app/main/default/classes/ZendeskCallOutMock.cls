/**************************************************************************
* @Name         ZendeskCallOutMock 
* @Author       Yuvraj 
* @Date         05/18/2023
* @Description  This class return fake response for the callout. 
**************************************************************************/
@isTest
public class ZendeskCallOutMock implements HttpCalloutMock {
    public Boolean IsSuccess = false;
    public HTTPResponse respond(HTTPRequest request) {
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        if(IsSuccess){
            response.setBody('{\"user_segments\":[{\"id\":360003020433,\"user_type\":\"signed_in_users\",\"group_ids\":[],\"organization_ids\":[],\"tags\":[],\"or_tags\":[],\"created_at\":\"2020-11-03T01:50:57Z\",\"updated_at\":\"2020-11-03T01:50:57Z\",\"built_in\":true,\"added_user_ids\":[],\"name\":\"Signed-inusers\"},{\"id\":360001982954,\"user_type\":\"staff\",\"group_ids\":[],\"organization_ids\":[],\"tags\":[],\"or_tags\":[],\"created_at\":\"2020-11-03T01:50:57Z\",\"updated_at\":\"2020-11-03T01:50:57Z\",\"built_in\":true,\"added_user_ids\":[],\"name\":\"Agentsandadmins\"},{\"id\":4409674817939,\"user_type\":\"signed_in_users\",\"group_ids\":[],\"organization_ids\":[],\"tags\":[\"steventest\"],\"or_tags\":[],\"created_at\":\"2021-11-02T11:47:26Z\",\"updated_at\":\"2021-11-02T11:47:26Z\",\"built_in\":false,\"added_user_ids\":[],\"name\":\"GPEmployees\"},{\"id\":1500000184641,\"user_type\":\"signed_in_users\",\"group_ids\":[],\"organization_ids\":[],\"tags\":[\"professional\",\"pers_professional\"],\"or_tags\":[],\"created_at\":\"2021-04-21T19:26:31Z\",\"updated_at\":\"2022-09-27T14:27:49Z\",\"built_in\":false,\"added_user_ids\":[],\"name\":\"Professional\"},{\"id\":1500000184621,\"user_type\":\"signed_in_users\",\"group_ids\":[],\"organization_ids\":[],\"tags\":[\"client\",\"pers_client\"],\"or_tags\":[],\"created_at\":\"2021-04-21T19:25:51Z\",\"updated_at\":\"2023-03-23T08:27:02Z\",\"built_in\":false,\"added_user_ids\":[12753647783187],\"name\":\"Customer\"},{\"id\":1500000105101,\"user_type\":\"signed_in_users\",\"group_ids\":[],\"organization_ids\":[],\"tags\":[],\"or_tags\":[],\"created_at\":\"2021-02-11T17:43:14Z\",\"updated_at\":\"2021-02-12T15:06:41Z\",\"built_in\":false,\"added_user_ids\":[430128079734],\"name\":\"Spain\"},{\"id\":1500000107662,\"user_type\":\"signed_in_users\",\"group_ids\":[],\"organization_ids\":[],\"tags\":[],\"or_tags\":[],\"created_at\":\"2021-02-11T17:41:49Z\",\"updated_at\":\"2021-02-12T15:14:59Z\",\"built_in\":false,\"added_user_ids\":[1501691107761],\"name\":\"Ireland\"}],\"page\":1,\"previous_page\":null,\"next_page\":null,\"per_page\":100,\"page_count\":1,\"count\":7}');
            response.setStatusCode(200);
        }else{
            response.setBody('Faield callout!!');
            response.setStatusCode(400);  
        }
        return response; 
    }
}