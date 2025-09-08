public without sharing class CategoryController {
  public CategoryController() {
  }

  @testVisible
  private static ArticleService articleService = new ArticleService();

  @testVisible
  private static SetupService setupService = new SetupService();

  @testVisible
  private static CategoryService categoryService = new CategoryService();

  @testVisible
  private static SyncDataService syncDataService = new SyncDataService();

  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  @testVisible
  private static EventHelper eventHelper = new EventHelper();

  @AuraEnabled(cacheable=true)
  public static GenericResponse getCategoryOrderedArticles(String articleId) {
    try {
      categoryService.setOAuthToken(setupService.getToken());
      categoryService.setUser(setupService.getUser());

      List<CategoryService.Categorization> categorizations = categoryService.getCategorizationsForArticle(
        articleId,
        false
      );

      Map<String, Map<String, List<ZendeskArticle>>> articlesByCategoryAndSection = new Map<String, Map<String, List<ZendeskArticle>>>();
      for (CategoryService.Categorization categorization : categorizations) {
        Long sectionId = categorization.sectionId;

        if (sectionId != null) {
          Map<String, List<ZendeskArticle>> articlesBySection = articlesByCategoryAndSection.get(
            categorization.categoryLabel
          );

          if (articlesBySection == null) {
            articlesBySection = new Map<String, List<ZendeskArticle>>();
          }

          List<ZendeskArticle> articles = categoryService.listForSection(
            sectionId
          );

          articlesBySection.put(categorization.sectionLabel, articles);

          articlesByCategoryAndSection.put(
            categorization.categoryLabel,
            articlesBySection
          );
        }
      }

      ArticleOrderDTO dto = new ArticleOrderDTO();
      dto.articles = articlesByCategoryAndSection;
      dto.show = categoryService.articleHasExternalCategories(articleId);

      logHelperInstance.addLog(
        'CategoryController',
        'getCategoryOrderedArticles',
        'Zendesk Articles: ' + JSON.serialize(dto)
      );

      return new GenericResponse(true, null, JSON.serialize(dto));
    } catch (Exception e) {
      if (e instanceof GPUserException) {
        logHelperInstance.addLog(
          'CategoryController',
          'getCategoryOrderedArticles',
          'GPUserException: ' + e.getMessage()
        );
        return new GenericResponse(false, e.getMessage(), null);
      } else {
        logHelperInstance.addLog(
          'CategoryController',
          'getCategoryOrderedArticles',
          'Exception: ' + e.getMessage()
        );
        return new GenericResponse(
          false,
          CustomMessages.GENERIC_GET_ORDERED_ARTICLES_FAIL,
          null
        );
      }
    } finally {
      System.enqueueJob(new LogHelper(LogHelper.logs));
    }
  }

  @AuraEnabled
  public static GenericResponse updateArticlePositions(
    Map<Long, Integer> articlePositions
  ) {
    try {
      logHelperInstance.addLog(
        'CategoryController',
        'updateArticlePositions',
        'Update Positions: ' + articlePositions
      );

      categoryService.setOAuthToken(setupService.getToken());
      categoryService.setUser(setupService.getUser());

      categoryService.updateArticlePosition(articlePositions);

      return new GenericResponse(true, null, null);
    } catch (Exception e) {
      if (e instanceof GPUserException) {
        logHelperInstance.addLog(
          'CategoryController',
          'updateArticlePositions',
          'GPUserException: ' + e.getMessage()
        );
        return new GenericResponse(false, e.getMessage(), null);
      } else {
        logHelperInstance.addLog(
          'CategoryController',
          'updateArticlePositions',
          'Exception: ' + e.getMessage()
        );
        return new GenericResponse(
          false,
          CustomMessages.GENERIC_UPDATE_ARTICLE_POSITIONS_FAIL,
          null
        );
      }
    } finally {
      System.enqueueJob(new LogHelper(LogHelper.logs));
    }
  }

  @AuraEnabled(cacheable=true)
  public static GenericResponse getArticleProperties(String articleVersionId) {
    try {
      categoryService.setOAuthToken(setupService.getToken());
      categoryService.setUser(setupService.getUser());

      List<CategoryService.Categorization> categorizations = categoryService.getCategorizationsForArticle(
        articleVersionId,
        false
      );
      Map<String, List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>> articlePropertiesByCategory = new Map<String, List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>>();

      logHelperInstance.addLog(
        'CategoryController',
        'getArticleProperties',
        'categorizations' + categorizations
      );

      for (CategoryService.Categorization categorization : categorizations) {
        if (categorization.sectionId != null) {
          List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> articlePropertiesList = articlePropertiesByCategory.get(
            categorization.categoryLabel
          );
          if (articlePropertiesList == null) {
            articlePropertiesList = new List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>();
          }
          ArticleAllPropertiesDTO.ArticlePropertiesDTO articleProperties = new ArticleAllPropertiesDTO.ArticlePropertiesDTO();
          articleProperties.sectionLabel = categorization.sectionLabel;
          articleProperties.sectionId = categorization.sectionId;

          ArticleSyncData__c articleSyncData = syncDataService.findSyncData(
            articleVersionId,
            String.valueOf(categorization.sectionId)
          );

          articleProperties.promoted = (articleSyncData != null)
            ? articleSyncData.ZendeskPromoted__c
            : false;

          articleProperties.comments = (articleSyncData != null)
            ? articleSyncData.ZendeskComments__c
            : false;

          articlePropertiesList.add(articleProperties);

          articlePropertiesByCategory.put(
            categorization.categoryLabel,
            articlePropertiesList
          );
        }
      }

      ArticleAllPropertiesDTO dto = new ArticleAllPropertiesDTO();
      dto.articlePropertiesByCategory = articlePropertiesByCategory;
      dto.show = categoryService.articleHasExternalCategories(articleVersionId);

      logHelperInstance.addLog(
        'CategoryController',
        'getArticleProperties',
        'ArticleAllPropertiesDTO: ' + JSON.serialize(dto)
      );

      return new GenericResponse(true, null, JSON.serialize(dto));
    } catch (Exception e) {
      if (e instanceof GPUserException) {
        logHelperInstance.addLog(
          'CategoryController',
          'getArticleProperties',
          'GPUserException: ' + e.getMessage()
        );
        return new GenericResponse(false, e.getMessage(), null);
      } else {
        logHelperInstance.addLog(
          'CategoryController',
          'getArticleProperties',
          'Exception: ' + e.getMessage()
        );
        return new GenericResponse(
          false,
          CustomMessages.GENERIC_GET_ARTICLE_PROPERTIES_FAIL,
          null
        );
      }
    } finally {
      System.enqueueJob(new LogHelper(LogHelper.logs));
    }
  }

  @AuraEnabled
  public static GenericResponse updateArticleProperties(
    String articleVersionId,
    List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> articlePropertiesList,
    List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> newArticlePropertiesList
  ) {
    try {
      logHelperInstance.addLog(
        'CategoryController',
        'updateArticleProperties',
        'articlePropertiesList: ' + articlePropertiesList
      );
      logHelperInstance.addLog(
        'CategoryController',
        'updateArticleProperties',
        'newArticlePropertiesList: ' + newArticlePropertiesList
      );

      articleService.setOAuthToken(setupService.getToken());
      articleService.setUser(setupService.getUser());

      List<ArticleSyncData__c> articleSyncDataList = new List<ArticleSyncData__c>();
      for (
        ArticleAllPropertiesDTO.ArticlePropertiesDTO articleProperties : articlePropertiesList
      ) {
        Long sectionId = articleProperties.sectionId;

        ArticleAllPropertiesDTO.ArticlePropertiesDTO newArticleProperties;
        for (
          ArticleAllPropertiesDTO.ArticlePropertiesDTO newArticlePropertiesAux : newArticlePropertiesList
        ) {
          if (newArticlePropertiesAux.sectionId == sectionId) {
            newArticleProperties = newArticlePropertiesAux;
            break;
          }
        }

        Boolean promoted = null;
        if (articleProperties.promoted != newArticleProperties.promoted) {
          promoted = newArticleProperties.promoted;
        }

        Boolean comments = null;
        if (articleProperties.comments != newArticleProperties.comments) {
          comments = newArticleProperties.comments;
        }

        if (promoted != null || comments != null) {
          ArticleSyncData__c articleSyncData = articleService.updateArticleProperties(
            articleVersionId,
            String.valueOf(sectionId),
            promoted,
            comments
          );
          articleSyncDataList.add(articleSyncData);
        }
      }

      logHelperInstance.addLog(
        'CategoryController',
        'updateArticleProperties',
        'articleSyncDataList: ' + articleSyncDataList
      );

      syncDataService.updateArticleSyncDataList(articleSyncDataList);

      return new GenericResponse(true, null, null);
    } catch (Exception e) {
      if (e instanceof GPUserException) {
        logHelperInstance.addLog(
          'CategoryController',
          'updateArticleProperties',
          'GPUserException: ' + e.getMessage()
        );
        return new GenericResponse(false, e.getMessage(), null);
      } else {
        logHelperInstance.addLog(
          'CategoryController',
          'updateArticleProperties',
          'Exception: ' + e.getMessage()
        );
        return new GenericResponse(
          false,
          CustomMessages.GENERIC_UPDATE_ARTICLE_PROPERTIES_FAIL,
          null
        );
      }
    } finally {
      System.enqueueJob(new LogHelper(LogHelper.logs));
    }
  }
}