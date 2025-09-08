public with sharing class NamedCredentialsDAO {
  public NamedCredentialsDAO() {
  }

  public String getS3APIEndpoint() {
    List<NamedCredential> namedCredentialsList = [
      SELECT Endpoint
      FROM NamedCredential
      WHERE DeveloperName = 'S3_API'
    ];

    if (namedCredentialsList.size() > 0) {
      return namedCredentialsList.get(0).Endpoint;
    } else {
      return null;
    }
  }

  public String getIntercomHelpCenterEndpoint() {
    List<NamedCredential> namedCredentialsList = [
      SELECT Endpoint
      FROM NamedCredential
      WHERE DeveloperName = 'INTERCOM_HELP_CENTER'
    ];

    if (namedCredentialsList.size() > 0) {
      return namedCredentialsList.get(0).Endpoint;
    } else {
      return null;
    }
  }
}