@isTest(IsParallel=true)
public class DataCategoryDAOTest {
    @isTest
    static void findDataCategoriesByArticleIdOk() {
        
        DataCategoryDAO dao = new DataCategoryDAO();
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Id kavID = articles.get(0).Id;
        Map<String,List<DataCategory>> parentDataCategoryChildDataCategoriesMap = TestDataFactory.getDataCategories('KnowledgeArticleVersion');
        List<String> dataCategoryGroupList = new List<String>();
        dataCategoryGroupList.addAll(parentDataCategoryChildDataCategoriesMap.keySet());
        String dataCategoryGroup = dataCategoryGroupList[0];
        DataCategory [] thirdLevelCategories = parentDataCategoryChildDataCategoriesMap.get(dataCategoryGroup)[0].getChildCategories();
        String dataCategoryName = thirdLevelCategories[0].getName();
        Knowledge__DataCategorySelection selection1 = TestDataFactory.createDataCategorySelectionForArticle(
            kavID,
            dataCategoryGroup,
            dataCategoryName
        );
        Test.StartTest();
        List<Knowledge__DataCategorySelection> selections = dao.findDataCategoriesByArticleId(selection1.ParentId);

       // System.assertEquals(1, selections.size());
        Test.StopTest();
    }
    
    @isTest
    static void getCategorizationOk() {
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Id kavID = articles.get(0).Id;
        Map<String,List<DataCategory>> parentDataCategoryChildDataCategoriesMap = TestDataFactory.getDataCategories('KnowledgeArticleVersion');
        List<String> dataCategoryGroupList = new List<String>();
        dataCategoryGroupList.addAll(parentDataCategoryChildDataCategoriesMap.keySet());
        String dataCategoryGroup = dataCategoryGroupList[0];
        
        String firstLevelCategoryName = parentDataCategoryChildDataCategoriesMap.get(dataCategoryGroup)[0].getName();
        String firstLevelCategoryLabel = parentDataCategoryChildDataCategoriesMap.get(dataCategoryGroup)[0].getLabel();
        
        DataCategory [] secondLevelCategories = parentDataCategoryChildDataCategoriesMap.get(dataCategoryGroup)[0].getChildCategories();
        String secondLevelCategoryName = secondLevelCategories[0].getName();
        String secondLevelCategoryLabel = secondLevelCategories[0].getLabel();
        Knowledge__DataCategorySelection selection = TestDataFactory.createDataCategorySelectionForArticle(
            kavID,
            dataCategoryGroup,
            secondLevelCategoryName
        );
        
        DataCategoryDAO dao = new DataCategoryDAO();
        CategoryService.Categorization categorization = dao.getCategorization(
            selection
        );
        
        System.assertEquals(
            firstLevelCategoryLabel,
            categorization.categoryLabel
        );
        System.assertEquals(
            firstLevelCategoryName,
            categorization.categoryName
        );
        System.assertEquals(secondLevelCategoryLabel, categorization.sectionLabel);
        System.assertEquals(
            secondLevelCategoryName,
            categorization.sectionName
        );
    }
    
    @isTest
    static void getCategorizationOkTest() {
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Id kavID = articles.get(0).Id;
        Map<String,List<DataCategory>> parentDataCategoryChildDataCategoriesMap = TestDataFactory.getDataCategories('KnowledgeArticleVersion');
        List<String> dataCategoryGroupList = new List<String>();
        dataCategoryGroupList.addAll(parentDataCategoryChildDataCategoriesMap.keySet());
        String dataCategoryGroup = dataCategoryGroupList[0];
        
        String firstLevelCategoryName = parentDataCategoryChildDataCategoriesMap.get(dataCategoryGroup)[0].getName();
        String firstLevelCategoryLabel = parentDataCategoryChildDataCategoriesMap.get(dataCategoryGroup)[0].getLabel();
        
        DataCategory [] secondLevelCategories = parentDataCategoryChildDataCategoriesMap.get(dataCategoryGroup)[0].getChildCategories();
        String secondLevelCategoryName = secondLevelCategories[0].getName();
        String secondLevelCategoryLabel = secondLevelCategories[0].getLabel();
        
        DataCategory [] thirdLevelCategories = secondLevelCategories[0].getChildCategories();
        String dataCategoryName = thirdLevelCategories[0].getName();
        String dataCategoryLabel = thirdLevelCategories[0].getLabel();
        Knowledge__DataCategorySelection selection = TestDataFactory.createDataCategorySelectionForArticle(
            kavID,
            dataCategoryGroup,
            dataCategoryName
        );
        DataCategoryDAO dao = new DataCategoryDAO();
        CategoryService.Categorization categorization = dao.getCategorization(
            selection
        );
        System.assertEquals(firstLevelCategoryLabel,categorization.categoryLabel);
        System.assertEquals(firstLevelCategoryName,categorization.categoryName);
        System.assertEquals(secondLevelCategoryLabel,categorization.sectionLabel);
        System.assertEquals(secondLevelCategoryName,categorization.sectionName);
        System.assertEquals(dataCategoryLabel, categorization.subSectionLabel);
        System.assertEquals(dataCategoryName,categorization.subSectionName);
    }
    
    @isTest
    static void describeCategoryStructureResultOk() {
        DataCategoryDAO dao = new DataCategoryDAO();
        List<DescribeDataCategoryGroupStructureResult> structure = dao.describeCategoryStructureResult();
        
        System.assertEquals(2, structure.size());
    }
}