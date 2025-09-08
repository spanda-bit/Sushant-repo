@isTest(IsParallel=true)
public class IntercomCollectionServiceTest {
  @isTest
  static void authenticateOk() {
    IntercomCollectionService collectionService = new IntercomCollectionService();
    IntercomHelpCenterAPIMock helpCenterAPIMock = new IntercomHelpCenterAPIMock();

    collectionService.helpCenterAPI = (IntercomHelpCenterAPI) Test.createStub(
      IntercomHelpCenterAPI.class,
      helpCenterAPIMock
    );

    System.Test.startTest();
    collectionService.authenticate();
    System.Test.stopTest();

    System.assertEquals(1, helpCenterAPIMock.setAccessTokenCallCount);
  }

  @isTest
  static void getCollectionsOk() {
    IntercomCollectionService collectionService = new IntercomCollectionService();
    IntercomHelpCenterAPIMock helpCenterAPIMock = new IntercomHelpCenterAPIMock();

    collectionService.helpCenterAPI = (IntercomHelpCenterAPI) Test.createStub(
      IntercomHelpCenterAPI.class,
      helpCenterAPIMock
    );

    List<IntercomCollection> expectedCollections = new List<IntercomCollection>();

    IntercomCollection collection1 = new IntercomCollection();
    collection1.id = '123';
    collection1.name = 'Collection 1';
    expectedCollections.add(collection1);

    IntercomCollection collection2 = new IntercomCollection();
    collection2.id = '456';
    collection2.name = 'Collection 2';
    expectedCollections.add(collection2);

    helpCenterAPIMock.listAllCollectionseResponse = expectedCollections;

    System.Test.startTest();
    List<IntercomCollection> actualCollections = collectionService.getCollections();
    System.Test.stopTest();

    System.assertEquals(collection1.id, actualCollections[0].id);
    System.assertEquals(collection1.name, actualCollections[0].name);
    System.assertEquals(collection2.id, actualCollections[1].id);
    System.assertEquals(collection2.name, actualCollections[1].name);
  }
}