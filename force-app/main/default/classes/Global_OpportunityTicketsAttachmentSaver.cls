global with sharing class Global_OpportunityTicketsAttachmentSaver {
    
    webservice static void saveAsAttachment(Id opportunityId, String pageToGo) {
        PageReference pdf;
        String fileName = '';
        if(pageToGo == 'deliveryTicket') {
        	pdf = Page.OpportunityDeliveryTicketPDF;
            fileName = 'Delivery Ticket - ' + Date.today().format() + '.pdf';
        } else if (pageToGo == 'serviceCall') {
            pdf = Page.OpportunityServiceCallPDF;
              fileName = 'Service Call Ticket - ' + Date.today().format() + '.pdf';
        } else {
            pdf = Page.OpportunityPickUpPDF;
              fileName = 'Pick Up Ticket- ' + Date.today().format() + '.pdf';
        }
        
        pdf.getParameters().put('Id',opportunityId);
        
        Attachment attachment = new Attachment();
        
        Blob body;     
        if(Test.isRunningTest()) {
            body =  Blob.valueOf('Testing Blob data'); 
        } else {
            try {
                body = pdf.getContentAsPDF();
            } catch (VisualforceException e) {
                body = Blob.valueOf('Something went wrong on save. Please contact Salesforce admin.');
                System.debug('Error when trying to get content from page: ' + e);
            }            
        }
        
        attachment.Body = body;
        
        attachment.Name = fileName;
        attachment.IsPrivate = false;
        attachment.ParentId = opportunityId;
        try {
            insert attachment;
        } catch (DMLException e) {
            System.debug('Error when trying to insert attachment: ' + e);
        }
        
    }
}