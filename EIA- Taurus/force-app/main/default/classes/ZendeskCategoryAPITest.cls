@isTest(IsParallel=true)
public class ZendeskCategoryAPITest {
  private static ZendeskCategoryAPI zendeskCategoryAPI = new ZendeskCategoryAPI(
    null,
    null
  );

  public ZendeskCategoryAPITest() {
  }

  @isTest
  static void getCategoriesOk() {
    GetCategoriesResponse response = new GetCategoriesResponse();
    response.categories = new List<ZendeskCategory>();

    ZendeskCategory category1 = new ZendeskCategory();
    category1.id = 123;
    category1.name = 'Category A';
    response.categories.add(category1);

    ZendeskCategory category2 = new ZendeskCategory();
    category2.id = 456;
    category2.name = 'Category B';
    response.categories.add(category2);

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(response),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    List<ZendeskCategory> categories;
    Test.startTest();
    categories = zendeskCategoryAPI.getCategories('en-es');
    Test.stopTest();

    system.assertEquals(categories[0].id, category1.id);
    system.assertEquals(categories[0].name, category1.name);

    system.assertEquals(categories[1].id, category2.id);
    system.assertEquals(categories[1].name, category2.name);
  }
}