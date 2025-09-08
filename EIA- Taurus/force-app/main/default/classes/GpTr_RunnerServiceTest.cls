@isTest(IsParallel=true)
public class GpTr_RunnerServiceTest {
    
    @isTest static void shouldExecuteTests() {
        // given
        
        
        // when
        String result = GpTr_RunnerService.executeTests();

        // then
        System.assert(result != null);
    }
    
}