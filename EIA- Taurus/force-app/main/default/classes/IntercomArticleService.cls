public with sharing class IntercomArticleService {
    @testVisible
    private IntercomArticlesAPI articlesAPI = new IntercomArticlesAPI();
    
    @testVisible
    private IntercomMediaService intercomMediaService = new IntercomMediaService();
    
    @testVisible
    private ArticleService articleService = new ArticleService();
    
    @testVisible
    protected CustomMetadataDAO customMetadataDAO = new CustomMetadataDAO();
    
    @testVisible
    private LogHelper logHelperInstance = new LogHelper();
    
    private String authorId;
    
    public IntercomArticleService() {
        authorId = customMetadataDAO.getIntercomArticleAuthor();
    }
    
    public void authenticate() {
        articlesAPI.setAccessToken();
    }
    
    public IntercomArticle getArticle(String articleId) {
        logHelperInstance.addLog(
            'IntercomArticleService',
            'getArticle',
            'ArticleId: ' + articleId
        );
        
        return articlesAPI.getArticle(articleId);
    }
    
    public IntercomArticle createArticle(
        Knowledge__kav articleVersion,
        String sectionId
    ) {
        logHelperInstance.addLog(
            'IntercomArticleService',
            'createArticle',
            'SectionId: ' + sectionId
        );
        
        IntercomArticle article = generateArticle(articleVersion, sectionId);
        article = intercomMediaService.replaceLinkedArticles(article);
        article = intercomMediaService.replaceArticleImagesWithS3Ones(article);
        return articlesAPI.createArticle(article);
    }
    
    public IntercomArticle updateArticle(
        Knowledge__kav articleVersion,
        String articleId
    ) {
        logHelperInstance.addLog(
            'IntercomArticleService',
            'updateArticle',
            'ArticleId: ' + articleId
        );
        
        IntercomArticle article = generateArticle(articleVersion, null);
        article = intercomMediaService.replaceLinkedArticles(article);
        article = intercomMediaService.replaceArticleImagesWithS3Ones(article);
        return articlesAPI.updateArticle(article, articleId);
    }
    
    public DeleteIntercomArticleResponse archiveArticle(String articleId) {
        logHelperInstance.addLog(
            'IntercomArticleService',
            'archiveArticle',
            'ArticleId: ' + articleId
        );
        
        return articlesAPI.archiveArticle(articleId);
    }
    
    private IntercomArticle generateArticle(
        Knowledge__kav articleVersion,
        String sectionId
    ) {
        IntercomArticle article = new IntercomArticle();
        String body = articleService.getArticleBody(articleVersion);
        
        article.title = articleVersion.Title;
        article.body = body;
        article.state = 'published';
        article.author_id = authorId;
        
        if (sectionId != null) {
            article.parent_id = sectionId;
        }
        
        logHelperInstance.addLog(
            'IntercomArticleService',
            'generateArticle',
            'Title: ' +
            article.title +
            ' Author_id: ' +
            article.author_id +
            ' Parent_id: ' +
            article.parent_id
        );
        
        return article;
    }
}