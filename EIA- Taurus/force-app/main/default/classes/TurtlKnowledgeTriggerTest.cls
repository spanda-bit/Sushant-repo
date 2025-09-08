@isTest(IsParallel=true)
public class TurtlKnowledgeTriggerTest {

    @TestSetup
    static void makeData(){
         // Query for an existing RecordType for the Knowledge__kav object.
         Id turtlRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Knowledge__kav' AND DeveloperName = 'Turtl'].Id;
        
         // Insert a new Knowledge__kav record for the test.
         Knowledge__kav k = new Knowledge__kav(
             RecordTypeId = turtlRecordTypeId,
             Title = 'Test Knowledge',
             UrlName = 'Test-Knowledge-' + DateTime.now().format('yyyyMMddHHmmss'),
             trt_p_sup_ben_one_cov_table__c = '<table><colgroup><col style="width: 103pt;" width="137"></col><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Afghanistan</td><td colspan="1" rowspan="1">AF</td></tr><tr><td colspan="1" rowspan="1">Åland</td><td colspan="1" rowspan="1">AX</td></tr><tr><td colspan="1" rowspan="1">Albania</td><td colspan="1" rowspan="1">AL</td></tr><tr><td colspan="1" rowspan="1">Algeria</td><td colspan="1" rowspan="1">DZ</td></tr><tr><td colspan="1" rowspan="1">American Samoa</td><td colspan="1" rowspan="1">AS</td></tr><tr><td colspan="1" rowspan="1">Andorra</td><td colspan="1" rowspan="1">AA</td></tr></tbody></table>',
             trt_sup_ben_one_pricing_table__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Acre</td><td colspan="1" rowspan="1">Acre</td></tr><tr><td colspan="1" rowspan="1">Alagoas</td><td colspan="1" rowspan="1">Alagoasj</td></tr></tbody></table>',
             trt_additional_cov_info_table_one__c = '<table><tbody><tr><td colspan="1" rowspan="1">sdf</td><td colspan="1" rowspan="1">sdf</td></tr><tr><td colspan="1" rowspan="1">dsf</td><td colspan="1" rowspan="1">sdfjkasdjkjksad</td></tr></tbody></table>',
             trt_additional_cov_info_table_two__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Acre</td><td colspan="1" rowspan="1">Acre</td></tr><tr><td colspan="1" rowspan="1">Alagoas</td><td colspan="1" rowspan="1">Alagoas</td></tr><tr><td colspan="1" rowspan="1">jksad</td><td colspan="1" rowspan="1">Testing1</td></tr></tbody></table>',
             trt_additional_cov_info_table_thre__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Acre</td><td colspan="1" rowspan="1">Acre</td></tr><tr><td colspan="1" rowspan="1">Alagoas</td><td colspan="1" rowspan="1">Alagoas</td></tr><tr><td colspan="1" rowspan="1">jksad</td><td colspan="1" rowspan="1">Testing</td></tr></tbody></table>',
             trt_additional_cov_tables__c = '3'
         );
         insert k;
    }

    @IsTest
    static void validateUpdateKnowledge(){

        Knowledge__kav record = [SELECT Id, trt_p_sup_ben_one_cov_table__c, trt_sup_ben_one_pricing_table__c, trt_additional_cov_info_table_one__c, trt_additional_cov_info_table_thre__c, trt_additional_cov_tables__c FROM Knowledge__kav WHERE Title = 'Test Knowledge' LIMIT 1];
        
        Test.startTest();
        record.trt_p_sup_ben_one_cov_table__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Header 1</td><td colspan="1" rowspan="1">Header 2</td></tr><tr><td colspan="1" rowspan="1">A</td><td colspan="1" rowspan="1">B</td></tr></tbody></table>';
        record.trt_sup_ben_one_pricing_table__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Pricing Header 1 Pricing</td><td colspan="1" rowspan="1">Header 2</td></tr><tr><td colspan="1" rowspan="1">Abc</td><td colspan="1" rowspan="1">Def</td></tr></tbody></table>';
        record.trt_additional_cov_info_table_one__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Additional Header 1 Additional</td><td colspan="1" rowspan="1">Header 2</td></tr><tr><td colspan="1" rowspan="1"><font color="#000000" face="Calibri, sans-serif">PQR</font></td><td colspan="1" rowspan="1">123</td></tr></tbody></table>';
        record.trt_additional_cov_info_table_two__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Additional 2 Header 1 Additional 2 </td><td colspan="1" rowspan="1">Header 2</td></tr><tr><td colspan="1" rowspan="1"><font color="#000000" face="Calibri, sans-serif">QWERTY</font></td><td colspan="1" rowspan="1">09876</td></tr></tbody></table>';
        record.trt_additional_cov_info_table_thre__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Additional 3 Header 1 Additional 3</td><td colspan="1" rowspan="1">Header 2</td></tr><tr><td colspan="1" rowspan="1">A</td><td colspan="1" rowspan="1">B</td></tr></tbody></table>';
        record.trt_additional_cov_tables__c = '2';

        update record;

        Test.stopTest();

        record = [SELECT Id, trt_p_sup_ben_one_cov_table_array__c, trt_sup_ben_one_pricing_table_array__c, trt_additional_cov_info_table_one_array__c, trt_additional_cov_info_table_two_array__c, trt_additional_cov_info_tab_three_array__c, trt_additional_cov_tables_array__c FROM Knowledge__kav WHERE Title = 'Test Knowledge' LIMIT 1];

        System.assertEquals('[["Header 1","Header 2"],["A","B"]]', record.trt_p_sup_ben_one_cov_table_array__c , 'Table One array field is not as expected');
        System.assertEquals('[["Pricing Header 1 Pricing","Header 2"],["Abc","Def"]]', record.trt_sup_ben_one_pricing_table_array__c,'Table of Pricing array is not as expected');
        System.assertEquals('[["Additional Header 1 Additional","Header 2"],["PQR","123"]]',record.trt_additional_cov_info_table_one_array__c,'Table three array field is not as expected');
        System.assertEquals('[["Additional 2 Header 1 Additional 2","Header 2"],["QWERTY","09876"]]', record.trt_additional_cov_info_table_two_array__c, 'Table two array field is not as expected');
        System.assertEquals('[["Additional 3 Header 1 Additional 3","Header 2"],["A","B"]]',record.trt_additional_cov_info_tab_three_array__c, 'Table three array field is not as expected');
        System.assertEquals('one, two', record.trt_additional_cov_tables_array__c, 'Addionatial cov Tables array is not as expected');
        
    }

    @IsTest static void validateInsertKnowledge(){
        // Query for an existing RecordType for the Knowledge__kav object.
        Id turtlRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Knowledge__kav' AND DeveloperName = 'Turtl'].Id;
        
        // Insert a new Knowledge__kav record for the test.
        Knowledge__kav record = new Knowledge__kav(
            RecordTypeId = turtlRecordTypeId,
            Title = 'Test Knowledge 1',
            UrlName = 'Test-Knowledge-1' + DateTime.now().format('yyyyMMddHHmmss'),
            trt_p_sup_ben_one_cov_table__c = '<table><colgroup><col style="width: 103pt;" width="137"></col><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Afghanistan</td><td colspan="1" rowspan="1">AF</td></tr><tr><td colspan="1" rowspan="1">Åland</td><td colspan="1" rowspan="1">AX</td></tr><tr><td colspan="1" rowspan="1">Albania</td><td colspan="1" rowspan="1">AL</td></tr><tr><td colspan="1" rowspan="1">Algeria</td><td colspan="1" rowspan="1">DZ</td></tr><tr><td colspan="1" rowspan="1">American Samoa</td><td colspan="1" rowspan="1">AS</td></tr><tr><td colspan="1" rowspan="1">Andorra</td><td colspan="1" rowspan="1">AA</td></tr></tbody></table>',
            trt_sup_ben_one_pricing_table__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Acre</td><td colspan="1" rowspan="1">Acre</td></tr><tr><td colspan="1" rowspan="1">Alagoas</td><td colspan="1" rowspan="1">Alagoasj</td></tr></tbody></table>',
            trt_additional_cov_info_table_one__c = '<table><tbody><tr><td colspan="1" rowspan="1">sdf</td><td colspan="1" rowspan="1">sdf</td></tr><tr><td colspan="1" rowspan="1">dsf</td><td colspan="1" rowspan="1">sdfjkasdjkjksad</td></tr></tbody></table>',
            trt_additional_cov_info_table_two__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Acre</td><td colspan="1" rowspan="1">Acre</td></tr><tr><td colspan="1" rowspan="1">Alagoas</td><td colspan="1" rowspan="1">Alagoas</td></tr><tr><td colspan="1" rowspan="1">jksad</td><td colspan="1" rowspan="1">Testing1</td></tr></tbody></table>',
            trt_additional_cov_info_table_thre__c = '<table><colgroup><col style="width: 48pt;" width="64"></col></colgroup><tbody><tr><td colspan="1" rowspan="1">Acre</td><td colspan="1" rowspan="1">Acre</td></tr><tr><td colspan="1" rowspan="1">Alagoas</td><td colspan="1" rowspan="1">Alagoas</td></tr><tr><td colspan="1" rowspan="1">jksad</td><td colspan="1" rowspan="1">Testing</td></tr></tbody></table>',
            trt_additional_cov_tables__c = '3'
        );

        Test.startTest();
        insert record;
        Test.stopTest();

        record = [SELECT Id, trt_p_sup_ben_one_cov_table_array__c, trt_sup_ben_one_pricing_table_array__c, trt_additional_cov_info_table_one_array__c, trt_additional_cov_info_table_two_array__c, trt_additional_cov_info_tab_three_array__c, trt_additional_cov_tables_array__c FROM Knowledge__kav WHERE Title = 'Test Knowledge 1' LIMIT 1];

        System.assertEquals('[["Afghanistan","AF"],["Åland","AX"],["Albania","AL"],["Algeria","DZ"],["American Samoa","AS"],["Andorra","AA"]]', record.trt_p_sup_ben_one_cov_table_array__c, 'Table of Benefit array is not as expected');
        System.assertEquals('[["Acre","Acre"],["Alagoas","Alagoasj"]]', record.trt_sup_ben_one_pricing_table_array__c, 'Table of Pricing array is not as expected');
        System.assertEquals('[["sdf","sdf"],["dsf","sdfjkasdjkjksad"]]', record.trt_additional_cov_info_table_one_array__c, 'Table One array field is not as expected');
        System.assertEquals('[["Acre","Acre"],["Alagoas","Alagoas"],["jksad","Testing1"]]', record.trt_additional_cov_info_table_two_array__c, 'Table two array field is not as expected');
        System.assertEquals('[["Acre","Acre"],["Alagoas","Alagoas"],["jksad","Testing"]]', record.trt_additional_cov_info_tab_three_array__c, 'Table three array field is not as expected');
        System.assertEquals('one, two, three', record.trt_additional_cov_tables_array__c, 'Addionatial cov Tables array is not as expected');
    }
}