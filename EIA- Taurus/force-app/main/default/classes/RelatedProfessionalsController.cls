/**
 * @description       :
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 06-12-2024
 * @last modified by  : Maciej Konczal
 **/
public with sharing class RelatedProfessionalsController {
  @AuraEnabled(cacheable=true)
  public static Map<String, CountrySummary> getProfessionals(String accountId) {
    List<AggregateResult> aggResults = [
      SELECT COUNT(Id), Country__c, Professional_Status__c
      FROM Professional__c
      WHERE Account_Relation__c = :accountId AND EOR__c = TRUE
      GROUP BY Country__c, Professional_Status__c
      LIMIT 2000
    ];

    Map<String, CountrySummary> res = new Map<String, CountrySummary>();
    Set<String> countriesInScope = new Set<String>();
    for (AggregateResult ar : aggResults) {
      String country = (String) ar.get('Country__c');
      if (String.isBlank(country) || 'null'.equalsIgnoreCase(country)) {
        country = 'Unassigned';
      }
      countriesInScope.add(country);
      String status = (String) ar.get('Professional_Status__c');
      Integer counter = (Integer) ar.get('expr0');
      if (!res.containsKey(country)) {
        res.put(country, new CountrySummary());
      }
      res.get(country).byStatus.add(new ByStatus(status, counter));
      res.get(country).popsCount = res.get(country).popsCount + counter;
    }

    Map<String, String> countryCodes = new Map<String, String>();
    for (Country__c country : [
      SELECT Name, ISO_2_Code__c
      FROM Country__c
      WHERE Name IN :countriesInScope AND ISO_2_Code__c != NULL
    ]) {
      countryCodes.put(country.Name, country.ISO_2_Code__c);
    }
    for (String countryName : res.keySet()) {
      String countryCode = countryCodes.get(countryName);
      if (String.isNotBlank(countryCode)) {
        res.get(countryName).isoCode2 = countryCode.toLowerCase();
      }
    }
    return sort(res);
  }

  private static Map<String, CountrySummary> sort(
    Map<String, CountrySummary> unsorted
  ) {
    Map<String, CountrySummary> res = new Map<String, CountrySummary>();
    List<String> keys = new List<String>(unsorted.keySet());
    keys.sort();
    for (String key : keys) {
      res.put(key, unsorted.get(key));
    }
    return res;
  }

  public class CountrySummary {
    @AuraEnabled
    public String isoCode2;
    @AuraEnabled
    public Integer popsCount;
    @AuraEnabled
    public List<ByStatus> byStatus;

    public CountrySummary() {
      this.popsCount = 0;
      this.byStatus = new List<ByStatus>();
    }
  }

  public class ByStatus {
    @AuraEnabled
    public String status;
    @AuraEnabled
    public Integer counter;

    public ByStatus(String status, Integer counter) {
      this.status = status;
      this.counter = counter;
    }
  }
}