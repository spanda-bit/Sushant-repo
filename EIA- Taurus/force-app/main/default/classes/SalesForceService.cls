public with sharing class SalesForceService {
    @testVisible
    private CategoryService categoryService = new CategoryService();
    
    @testVisible
    private ArticleService articleService = new ArticleService();
    
    @testVisible
    private DataCategoryDAO dataCategoryDAO = new DataCategoryDAO();
    
    @testVisible
    private CustomMetadataDAO metadataDAO = new CustomMetadataDAO();
    
    @testVisible
    private final String EXTERNAL_CATEGORY_NAME = metadataDAO.getZendeskExternalCategoryName();
    
    public SalesForceService() {
    }
    
    @testVisible
    public class Categorization {
        public String categoryLabel;
        public String sectionLabel;
        public String subSectionLabel;
        public String categoryName;
        public String sectionName;
        public String subSectionName;
        public String categoryId;
        public String sectionId;
        public String subSectionId;
    }
    
    public Knowledge__kav getArticleVersion(Id articleVersionId) {
        return articleService.findArticleVersionById(articleVersionId);
    }
    
    public List<Categorization> getCategorizations() {
        List<CategoryService.Categorization> categorizations = categoryService.getAllCategorizations();
        return convertCategorization(categorizations);
    }
    
    public List<Categorization> getArticleCategories(Id articleVersionId) {
        List<CategoryService.Categorization> categorizations = new List<CategoryService.Categorization>();
        List<Knowledge__DataCategorySelection> dataCategories = dataCategoryDAO.findDataCategoriesByArticleId(
            articleVersionId
        );
        
        for (Knowledge__DataCategorySelection dataCategory : dataCategories) {
            if (dataCategory.DataCategoryGroupName == EXTERNAL_CATEGORY_NAME) {
                CategoryService.Categorization categorization = dataCategoryDAO.getCategorization(
                    dataCategory
                );
                
                if (
                    categorization.categoryLabel != null &&
                    categorization.sectionLabel != null
                ) {
                    categorizations.add(categorization);
                }
            }
        }
        return convertCategorization(categorizations);
    }
    
    private List<Categorization> convertCategorization(
        List<CategoryService.Categorization> categorizations
    ) {
        List<Categorization> salesForceCategorizations = new List<Categorization>();
        for (CategoryService.Categorization categorization : categorizations) {
            Categorization salesForceCategorization = new Categorization();
            salesForceCategorization.categoryLabel = categorization.categoryLabel;
            salesForceCategorization.sectionLabel = categorization.sectionLabel;
            salesForceCategorization.subSectionLabel = categorization.subSectionLabel;
            salesForceCategorization.categoryName = categorization.categoryName;
            salesForceCategorization.sectionName = categorization.sectionName;
            salesForceCategorization.subSectionName = categorization.subSectionName;
            salesForceCategorizations.add(salesForceCategorization);
        }
        return salesForceCategorizations;
    }
}