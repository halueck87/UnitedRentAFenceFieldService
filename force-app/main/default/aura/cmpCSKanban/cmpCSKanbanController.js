({
	doInit : function(component, event, helper) {
        helper.setUpRefresh(component,event,helper);
        helper.determineDate(component,event,helper);        
	}, 
    
    handleRefresh : function(component, event, helper) {
        helper.determineDate(component,event,helper);        
    },
    
    handleToggle : function(component, event, helper) {
        var checked = component.find("autorefresh").get("v.checked");
        if(checked == true) { //auto-refresh turned on
            console.log('auto-refresh turned ON');
         	helper.setUpRefresh(component, event, helper);   
        } else { //auto-refresh turned off
        	console.log('auto-refresh turned OFF');
            window.clearInterval(component.get("v.setIntervalId"));
            console.log('interval should be cleared...');
        }
    },
    
    handleDestroy : function(component, event, helper) {
        console.log('clear interval due to navigation');
        window.clearInterval(component.get("v.setIntervalId"));
    },
    
    setInterval : function(component, event, helper) {
        var newMin = component.find("minInput").get("v.value");
        component.set("v.minutes", newMin);
        console.log('New Interval: ' + newMin + ' minutes');
        window.clearInterval(component.get("v.setIntervalId"));
        helper.setUpRefresh(component, event, helper);   
    },
})