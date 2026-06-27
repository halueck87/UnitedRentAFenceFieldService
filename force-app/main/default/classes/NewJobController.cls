public class NewJobController {
	public Flow.Interview.New_Job myflow { get; set; }
	// Empty Constructor
    public NewJobController(ApexPages.StandardController sc) {
        
    }
    
    // Returns to newly created Apex Page
    public PageReference getMyRedirect() {
        
        Id returnId;
        if(myFlow == null) {
            System.debug('1');
            return null;
        } else { 
            PageReference send = new PageReference('/' + string.valueOf(myflow.getVariableValue('vOpportunityId')));
            send.setRedirect(true);
            System.debug('send:' + send);
            return send;
        }
    }
}