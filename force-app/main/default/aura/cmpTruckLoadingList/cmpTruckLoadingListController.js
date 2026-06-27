({
    doInit : function(component, event, helper) {
        var truckId = component.get("v.recordId");
        
        var tomorrow = new Date();
        tomorrow.setDate(tomorrow.getDate()+1);
        component.set('v.tomorrow', (tomorrow.getMonth() + 1) + '/' + tomorrow.getDate() + '/' +  tomorrow.getFullYear());
        
        var tomorrowText = (tomorrow.getMonth() + 1) + '/' + tomorrow.getDate() + '/' +  tomorrow.getFullYear();
        
        helper.loadList(component, truckId, tomorrowText);
    },
    
    dateChange : function(component, event, helper) {
        var truckId = component.get("v.recordId");
        var schedDate = component.find("schedDate").get("v.value");
        var splitDate = schedDate.split("-");
        var schedDateText = '';
        
        if(splitDate[1] != null) {
        	schedDateText = splitDate[1] + '/' + splitDate[2] + '/' + splitDate[0];    
        } else {
            schedDateText = schedDate;
        }
        
        component.set("v.tomorrow", schedDateText);
        
        helper.loadList(component,truckId,schedDateText);
    },
    
    print : function(component, event, helper){
      window.print();  
    }
    
})