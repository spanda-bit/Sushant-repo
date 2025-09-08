public class TopicDAO {
  public TopicDAO() {
  }

  public List<TopicAssignment> getArticleTopics(Id articleVersionID) {
    List<TopicAssignment> topicNames = [
      SELECT Topic.Name
      FROM TopicAssignment
      WHERE EntityId = :articleVersionID
    ];
    return topicNames;
  }
}