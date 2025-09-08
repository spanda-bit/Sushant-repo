public class DataCategoryDAO {
  public List<Knowledge__DataCategorySelection> findDataCategoriesByArticleId(
      Id articleId
  ) {
      List<Knowledge__DataCategorySelection> dataCategories = [
          SELECT ParentId, DataCategoryGroupName, DataCategoryName
          FROM Knowledge__DataCategorySelection
          WHERE ParentId = :articleId
      ];
      return dataCategories;
  }
  
  public CategoryService.Categorization getCategorization(
      Knowledge__DataCategorySelection dataCategory
  ) {
      CategoryService.Categorization result = new CategoryService.Categorization();
      List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResult = describeCategoryStructureResult();
      try {
          //Getting data from the result
          for (
              DescribeDataCategoryGroupStructureResult singleResult : describeCategoryStructureResult
          ) {
              if (singleResult.getName() == dataCategory.DataCategoryGroupName) {
                  //Get the top level category
                  DataCategory[] topLevelCategories = singleResult.getTopCategories();
                  
                  //Get first level categories
                  DataCategory[] firstLevelCategories = topLevelCategories[0]
                      .getChildCategories();
                  
                  for (DataCategory first : firstLevelCategories) {
                      DataCategory[] secondLevelCategory = first.getChildCategories();
                      
                      for (DataCategory second : secondLevelCategory) {
                          DataCategory[] thirdLevelCategory = second.getChildCategories();
                          if (second.getName() == dataCategory.DataCategoryName) {
                              result.categoryLabel = first.getLabel();
                              result.categoryName = first.getName();
                              result.sectionLabel = second.getLabel();
                              result.sectionName = second.getName();
                          }
                          
                          for (DataCategory third : thirdLevelCategory) {        
                              if (third.getName() == dataCategory.DataCategoryName) {
                                  result.categoryLabel = first.getLabel();
                                  result.categoryName = first.getName();
                                  result.sectionLabel = second.getLabel();
                                  result.sectionName = second.getName();
                                  result.subSectionLabel = third.getLabel();
                                  result.subSectionName = third.getName();
                              }                              
                          }
                      }
                  }
              }
          }
      } catch (Exception e) {
          throw new GPSystemException(
              'Error occured while getting article\'s categorization. Article Id: ' +
              dataCategory.ParentId +
              '. Exception message: ' +
              e.getMessage()
          );
      }
      return result;
  }
  
  public List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResult() {
      List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResult;
      try {
          //Making the call to the describeDataCategoryGroups to get the list of category groups associated
          List<String> objType = new List<String>();
          objType.add('KnowledgeArticleVersion');
          List<DescribeDataCategoryGroupResult> describeCategoryResult = Schema.describeDataCategoryGroups(
              objType
          );
          
          //Creating a list of pair objects to use as a parameter for the describe call
          List<DataCategoryGroupSobjectTypePair> pairs = new List<DataCategoryGroupSobjectTypePair>();
          
          //Looping throught the first describe result to create the list of pairs for the second describe call
          for (
              DescribeDataCategoryGroupResult singleResult : describeCategoryResult
          ) {
              DataCategoryGroupSobjectTypePair p = new DataCategoryGroupSobjectTypePair();
              p.setSobject(singleResult.getSobject());
              p.setDataCategoryGroupName(singleResult.getName());
              pairs.add(p);
          }
          
          describeCategoryStructureResult = Schema.describeDataCategoryGroupStructures(
              pairs,
              false
          );
      } catch (Exception e) {
          throw new GPSystemException(GPSystemException.CATEGORY_STRUCTURE_FAIL);
      }
      return describeCategoryStructureResult;
  }
}