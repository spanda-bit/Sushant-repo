public class ProcessKnowledgeRecords {
  public List<Knowledge__kav> selArticleLst;
  public String articleIds;

  // Constructor
  public ProcessKnowledgeRecords(ApexPages.StandardSetController cntlr) {
    selArticleLst = cntlr.getSelected();
    articleIds = '';
    for (Knowledge__kav article : selArticleLst) {
      articleIds += article.Id + ',';
    }
    articleIds = articleIds.removeEnd(',');
  }

  public PageReference redirectToLC() {
    String returnUrl =
      '/lightning/cmp/c__Publish_list?c__listofArticles=' + articleIds;
    PageReference pgReturnPage = new PageReference(returnUrl);
    pgReturnPage.setRedirect(true);
    return pgReturnPage;
  }
}