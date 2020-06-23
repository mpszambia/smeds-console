function enableFieldEditing(fieldName) {
    var field = document.getElementById(fieldName);
    field.style.display = "block";
    field.focus();
    //set it's value in the tempField for comparison purposes later
    var tempField = document.getElementById("tempField");
    if (field.type.indexOf("select") > -1) {
        tempField.value = field.options[field.selectedIndex].value;//if a select field, then use the text
    } else {
        tempField.value = field.value;//if a text field, use the value attribute
    }
}

function disableFieldEditing(field) {
    field.style.display = "none";
}


function saveFieldOnEnter(evt, saveFieldValue) {
    evt = (evt) ? evt : event;
    var target = (evt.target) ? evt.target : evt.srcElement;
    var charCode = (evt.charCode) ? evt.charCode : ((evt.which) ? evt.which : evt.keyCode);
    if (charCode === 13 || charCode === 3) {
        saveFieldValue(target);
    }
}


function updateHtmlField(field, newValue, suffix) {
    var fieldName = field.id;
    var htmlField = document.getElementById(fieldName + suffix);
    //now update the html value that the user sees
    htmlField.innerHTML = newValue;
}


function ifFieldValueChanged(field, tempField) {
    var newValue = field.value;
    var currentValue = document.getElementById(tempField).value;
    alert(currentValue+" = "+newValue);
    if (currentValue === newValue) {
        return false;
    }
    return true;
}