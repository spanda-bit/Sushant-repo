/**
 * @description       : Stores useful Account queries
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 01-17-2024
 * @last modified by  : Maciej Konczal
 **/
public with sharing class AccountSelector {

    public static List<Account> getAccountsWithOppsDynamic(
        Set<Id> accIds,
        Set<String> stages,
        Set<String> accFields,
        Set<String> oppFields
    ) {
        String q =
            'SELECT ' +
            String.join(new List<String>(accFields), ',') +
            ', (SELECT ' +
            String.join(new List<String>(oppFields), ',') +
            ' FROM Opportunities WHERE StageName = :stages ORDER BY CreatedDate DESC)' +
            ' FROM Account WHERE Id IN :accIds';
        return (List<Account>) Database.query(String.escapeSingleQuotes(q));
    }
}