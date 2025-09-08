@isTest(IsParallel=true)
public class TurtlTableRowExtractorTest {

    @isTest static void testExtractTableContent() {
        // Initialize instance of TurtlTableRowExtractor
        TurtlTableRowExtractor extractor = new TurtlTableRowExtractor();
        
        // Define a simple HTML table string
        String htmlTable = '<table><tr><td>Hello</td><td>GP</td></tr><tr><td>Foo</td><td>Bar</td></tr></table>';
        
        // Call the extractTableContent() method
        List<List<String>> result = extractor.extractTableContent(htmlTable);
        
        // Verify the results
        System.assertEquals(2, result.size(), 'There should be two rows in the table');
        System.assertEquals('Hello', result[0][0], 'First cell of first row should be "Hello"');
        System.assertEquals('GP', result[0][1], 'Second cell of first row should be "GP"');
        System.assertEquals('Foo', result[1][0], 'First cell of second row should be "Foo"');
        System.assertEquals('Bar', result[1][1], 'Second cell of second row should be "Bar"');
    }

    @isTest static void testConvertToJson() {
        // Initialize instance of TurtlTableRowExtractor
        TurtlTableRowExtractor extractor = new TurtlTableRowExtractor();
        
        // Define a list of list of strings
        List<List<String>> tableContent = new List<List<String>>();
        tableContent.add(new List<String>{'Hello', 'GP'});
        tableContent.add(new List<String>{'Foo', 'Bar'});
        
        // Call the convertToJson() method
        String result = extractor.convertToJson(tableContent);
        
        // Verify the results
        System.assertEquals('[["Hello","GP"],["Foo","Bar"]]', result, 'The resulting JSON should match the expected format');
    }
}