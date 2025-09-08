public class ZendeskArticleAPI extends ZendeskAPI {
    @testVisible
    private static LogHelper logHelperInstance = new LogHelper();
    
    public ZendeskArticleAPI(ZendeskOAuthToken token, ZendeskUser user) {
        super(token, user);
    }
    
    public ZendeskArticleAPI() {
    }
    
    public ZendeskArticle createArticle(
        String locale,
        String sectionId,
        ZendeskArticle article
    ) {
        Http http = new Http();
        
        HttpRequest request = new HttpRequest();
        
        String url =
            this.ZENDESK_BASEURL_NO_AUTH +
            '/api/v2/help_center/' +
            locale +
            '/sections/' +
            sectionId +
            '/articles';
        
        request.setEndpoint(url);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', '*/*');
        request.setHeader('Authorization', 'Bearer ' + this.token.full_token);
        
        if (user != null) {
            request.setHeader('X-On-Behalf-Of', String.valueOf(user.id));
        }
        
        CreateArticleRequest requestObject = new CreateArticleRequest();
        requestObject.article = article;
        requestObject.notify_subscribers = false;
        
        request.setBody(JSON.serialize(requestObject));
        system.debug('request*** '+request);
        system.debug('requestObject*** '+requestObject);
        system.debug('request getBody*** '+request.getBody());
        HttpResponse response = http.send(request);
        system.debug('response*** '+response);
        system.debug('response getBody*** '+response.getBody());
        logHelperInstance.addLog(
            'ZendeskArticleAPI',
            'createArticle',
            'STATUS CODE: ' +
            response.getStatusCode() +
            '. RESPONSE: ' +
            response.getBody()
        );
        
        if (response.getStatusCode() == 201) {
            CreateArticleResponse responseObject = (CreateArticleResponse) JSON.deserialize(
                response.getBody(),
                CreateArticleResponse.class
            );
            
            article = responseObject.article;
            
            return article;
        }
        
        return null;
    }
    
    public ZendeskArticle updateArticle(String locale, ZendeskArticle article) {
        Http http = new Http();
        
        HttpRequest request = new HttpRequest();
        
        String url =
            this.ZENDESK_BASEURL_NO_AUTH +
            '/api/v2/help_center/' +
            locale +
            '/articles/' +
            article.id;
        
        request.setEndpoint(url);
        request.setMethod('PUT');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', '*/*');
        request.setHeader('Authorization', 'Bearer ' + this.token.full_token);
        
        if (user != null) {
            request.setHeader('X-On-Behalf-Of', String.valueOf(user.id));
        }
        
        UpdateArticleRequest requestObject = new UpdateArticleRequest();
        requestObject.article = article;
        
        request.setBody(JSON.serialize(requestObject, true));
        
        HttpResponse response = http.send(request);
        
        logHelperInstance.addLog(
            'ZendeskArticleAPI',
            'updateArticle',
            'STATUS CODE: ' +
            response.getStatusCode() +
            '. RESPONSE: ' +
            response.getBody()
        );
        
        if (response.getStatusCode() == 200) {
            UpdateArticleResponse responseObject = (UpdateArticleResponse) JSON.deserialize(
                response.getBody(),
                UpdateArticleResponse.class
            );
            
            article = responseObject.article;
            
            return article;
        }
        
        return null;
    }
    
    public Boolean archiveArticle(String locale, String articleId) {
        Http http = new Http();
        
        HttpRequest request = new HttpRequest();
        String url =
            this.ZENDESK_BASEURL_NO_AUTH +
            '/api/v2/help_center/' +
            locale +
            '/articles/' +
            articleId;
        
        request.setEndpoint(url);
        request.setMethod('DELETE');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', '*/*');
        request.setHeader('Authorization', 'Bearer ' + this.token.full_token);
        
        if (user != null) {
            request.setHeader('X-On-Behalf-Of', String.valueOf(user.id));
        }
        
        HttpResponse response = http.send(request);
        
        logHelperInstance.addLog(
            'ZendeskArticleAPI',
            'archiveArticle',
            'STATUS CODE: ' +
            response.getStatusCode() +
            '. RESPONSE: ' +
            response.getBody()
        );
        
        if (response.getStatusCode() == 204) {
            return true;
        }
        return false;
    }
    
    public List<ZendeskArticle> listForSection(String locale, Long sectionId) {
        Http http = new Http();
        
        HttpRequest request = new HttpRequest();
        
        request.setMethod('GET');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', '*/*');
        request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN);
        Integer nextPageNumber = 0;
        List<ZendeskArticle> articles = new List<ZendeskArticle>();
        GetSectionArticlesResponse responseObject = new GetSectionArticlesResponse();
        
        do {
            nextPageNumber = nextPageNumber + 1;
            
            String url =
                this.ZENDESK_BASEURL +
                '/api/v2/help_center/' +
                locale +
                '/sections/' +
                sectionId +
                '/articles.json?page=' +
                nextPageNumber;
            request.setEndpoint(url);
            
            HttpResponse response = http.send(request);
            
            logHelperInstance.addLog(
                'ZendeskArticleAPI',
                'listForSection',
                'STATUS CODE: ' +
                response.getStatusCode() +
                '. RESPONSE: ' +
                response.getBody()
            );
            
            if (response.getStatusCode() == 200) {
                responseObject = (GetSectionArticlesResponse) JSON.deserialize(
                    response.getBody(),
                    GetSectionArticlesResponse.class
                );
                
                articles.addAll(responseObject.articles);
            } else {
                return null;
            }
        } while (responseObject.next_page != null);
        
        if (articles.size() > 0) {
            return articles;
        }
        
        return null;
    }
}