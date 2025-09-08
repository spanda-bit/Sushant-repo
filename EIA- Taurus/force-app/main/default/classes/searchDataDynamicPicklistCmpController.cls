/*
    * @description : Search object data by name, and filter data by filter condition.
    * @param : searchKey, objectApiName, fieldsToQuery, filterCondition
    * @return : List<sObject>
    * Jira Ticket : https://globalization-partners.atlassian.net/browse/EIA-
    * @author : Harpreet Singh
    * @date : 15-07-2025
*/
public with sharing class searchDataDynamicPicklistCmpController {
    @AuraEnabled(cacheable=true)
    public static List<sObject> searchData(String searchKey,String objectApiName, List<String> fieldsToQuery, String filterCondition, String searchField) {
        String key = '%' + searchKey + '%';
        String query = prepareQueryString(searchKey, fieldsToQuery, objectApiName, filterCondition, searchField);
        List<sObject> dataTOReturn = Database.query(query);
        return dataTOReturn;
    }
    @AuraEnabled(cacheable=true)
    public static List<sObject> getData(String objectApiName, List<String> fieldsToQuery, String filterCondition, String searchField){
        String query = prepareQueryString('', fieldsToQuery, objectApiName, filterCondition, searchField);
        query += ' LIMIT 500';
        return  Database.query(query);
    }
    private static String prepareQueryString(String searchKey, List<String> fieldsToQuery, String objectApiName, String filterCondition, String searchField){
        String query = 'SELECT ' + String.join(fieldsToQuery,', ')+' FROM ' + objectApiName;
    
        //add filter
        if(filterCondition != null && filterCondition != ''){
            query += ' WHERE ' + filterCondition;
        }
        if(searchKey != null && searchKey != ''){   
                query += filterCondition != null ? ' AND '+searchField+' LIKE \'%'+searchKey+'%\'' : ' WHERE '+searchField+' LIKE  \'%'+searchKey+'%\'';
        }
        query += ' ORDER BY '+searchField;
        system.debug(query);
        return query;
    }
}