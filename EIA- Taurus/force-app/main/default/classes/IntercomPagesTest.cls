@isTest(IsParallel=true)
public class IntercomPagesTest {
  @isTest
  static void testData() {
    IntercomPages item = new IntercomPages();
    item.next = 'next';
    item.page = 1;
    item.per_page = 10;
    item.prev = 'prev';
    item.total_pages = 10;
    item.type = 'type';
  }
}