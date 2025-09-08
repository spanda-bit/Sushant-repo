({
  onPageReferenceChange: function (cmp) {
    var myPageRef = cmp.get("v.pageReference");
    var articles = myPageRef.state.c__listofArticles;
    cmp.set("v.listofArticles", articles);
  },
  reInit: function () {
    $A.get("e.force:refreshView").fire();
  }
});