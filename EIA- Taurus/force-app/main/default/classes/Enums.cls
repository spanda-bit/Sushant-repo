public class Enums {
  public enum SyncStatus {
    NOT_SYNCED,
    SUCCESS,
    ERROR
  }

  public enum PublishStatus {
    Draft,
    Online,
    Archived
  }

  public enum ChangeEventType {
    TOPIC,
    ATTACHMENT
  }

  public enum ArticleRecordTypes {
    Additional_Resources_Articles,
    FAQ,
    Policy_Procedures,
    Solution_How_to
  }

  public enum FinishEventType {
    MAIN,
    ARTICLE,
    TOPICS,
    ATTACHMENTS,
    ABORT
  }

  public enum SideEffectType {
    INTERCOM_STATE_ARTICLE_DELETE,
    INTERCOM_STATE_ARTICLE_INSERT,
    INTERCOM_STATE_ARTICLE_UPDATE,
    INTERCOM_STATE_SECTION_DELETE,
    INTERCOM_STATE_SECTION_UPSERT
  }

  public enum EventSource {
    ZENDESK,
    INTERCOM
  }

  public Enums() {
  }
}