

function computeTransactionAmounts(sourceField, minimumLimit, sendLimit) {


    var totalAmountRcvdField = document.getElementById("totalAmountRcvd");
    var amountNumericField = document.getElementById("vehicleRegistration");
    var transferAmount;
    var amountTendered;
    var totalFees;
    var transferFee;

    //now make sure we remove the commas, if any
    if (sourceField === 'amountNumeric') {
        //check to make sure within limits
        if (Number(amountNumericField.value) > Number(sendLimit)) {
            amountNumericField.value = sendLimit;
            computeTransactionAmounts(sourceField);
            update('amountWords', 'amountNumeric');
        }
        if (Number(amountNumericField.value) < Number(minimumLimit)) {
            amountNumericField.value = minimumLimit;
            computeTransactionAmounts(sourceField);
            update('amountWords', 'amountNumeric');
        }
        //here, the client is sending the full transfer amount and paying for fees as well

        transferAmount = unformatCurrency(amountNumericField.value);

        //compute transfer fee off this amount
        //transferFee = computeTransferFee(transferAmount);
        transferFee = getCommissionFee();
        updateTransferFee(transferFee);

        //compute total
        totalFees = computeTotalFees();
        //and add the fees to the tendered amount;
        amountTendered = parseFloat(transferAmount) + parseFloat(totalFees);
        //then we update the total amount received field
        updateTotalAmountReceived(amountTendered);

        //and also indicate how much will be paid out to the recipient, which is the transfer amount
        updatePayoutAmount(transferAmount);

        //and update the admin and form values
        updateAdminAmountField(transferAmount);

        updateFormAmountField(transferAmount);

        return;

    } else if (sourceField === 'totalAmountRcvd') {
        transferFee = getCommissionFee();
        //check to make sure within limits
        if (Number(amountNumericField.value) >= Number(sendLimit)) {
            totalAmountRcvdField.value = Number(sendLimit) + Number(transferFee);
            computeTransactionAmounts(sourceField);
            update('amountWords', 'amountNumeric');
        }
        if (Number(amountNumericField.value) < Number(minimumLimit)) {
            totalAmountRcvdField.value = Number(minimumLimit) + Number(transferFee);
            computeTransactionAmounts(sourceField);
            update('amountWords', 'amountNumeric');
        }
        //here, the client only has the amount tendered, fees will be deducted from this amount
        amountTendered = unformatCurrency(totalAmountRcvdField.value);

        //compute transfer fee off this amount
        //transferAmount = computeTransferAmount(amountTendered);
        //now we have tendered amount minus the fees, let's see what fees are
        //		transferFee = computeTransferFee(transferAmount);

        //but if fees are less than amount tendered, ignore the transaction
        if (Number(amountTendered) < Number(transferFee)) {
            transferFee = 0;
            amountTendered = 0;
            totalFees = 0;
        }
        updateTransferFee(transferFee);
        //compute total
        totalFees = computeTotalFees();
        //and subtract  the value from the tendered amount
        transferAmount = parseFloat(amountTendered) - parseFloat(totalFees);
        //and also indicate how much will be paid out to the recipient, which is the transfer amount
        updatePayoutAmount(transferAmount);
        //and update the admin and form values
        updateAdminAmountField(transferAmount);
        updateFormAmountField(transferAmount);

        return;
    }

    //format all values
//    formatTransferCurrencyValues();

}

function updateFormAmountField(updateValue) {

    var amountNumericField = document.getElementById("vehicleRegistration");
    if (Number(updateValue) < 1) {
        updateValue = 0;
    }
    amountNumericField.value = roundNumber(updateValue, 2);


}

function updateAdminAmountField(updateValue) {

    var adminAmountField = document.getElementById("adminAmount");
    if (Number(updateValue) < 1) {
        updateValue = 0;
    }

    adminAmountField.value = roundNumber(updateValue, 2);
}

function updateTransferFee(transferFee) {
    var transferFeeField = document.getElementById("transferFee");
    if (transferFeeField) {

        transferFeeField.value = roundNumber(transferFee, 2);
    }
}


/**
 *
 * @param transferValue
 */
function computeTransferFee(transferValue) {
    /*transfer fee is a percentage of transfer value*/
    var percentage = document.getElementById("percentage").value;
    var transferFee = Number(Number(transferValue) * Number(Number(percentage) / 100));
    //admin fee is fixed fee
    var adminFee = document.getElementById("adminFee").value;
    transferFee = Number(transferFee) + Number(adminFee);
    return transferFee;
}

/**
 *  we use the tariff model, where the commission is 4% of the upper value of the band
 within which the money to be transferred appears. This is pre-calculated, stored in
 commission field on the form.
 */
function getCommissionFee() {
    var commissionFee = document.getElementById("commissionFee").value;

    return commissionFee;
}


function computeTransferAmount(transferValue) {
    var percentage = document.getElementById("percentage").value;
    var adminFee = document.getElementById("adminFee").value;
    //admin fee is fixed fee so subtract it first
    transferValue = (transferValue - Number(adminFee));
    //transfer fee is a percentage of transfer value, so we
    var transferFee;
    transferFee = transferValue / (1 + (percentage / 100));
    return transferFee;
}
/*
 Compute total fees = (transfer fee + notification charge)
 */
function computeTotalFees() {

    var transferFee = unformatCurrency(document.getElementById("transferFee").value);
    var notificationCharge = unformatCurrency(document.getElementById("notificationCharge").value);
    var feesTotal;
    feesTotal = parseFloat(transferFee) + parseFloat(notificationCharge);
    return feesTotal;
}

/*
 Actual value amount from the client.

 */
function updateTotalAmountReceived(totalAmount) {

    var totalAmountRcvdField = document.getElementById("totalAmountRcvd");

    totalAmountRcvdField.value = roundNumber(totalAmount, 2);
}
/*
 payout amount
 */
function updatePayoutAmount(payOutAmount) {
    var payOutAmtField = document.getElementById("payOutAmt");
    if (Number(payOutAmount) < 0) {
        payOutAmount = 0;
    }
    payOutAmtField.value = roundNumber(payOutAmount, 2);

}

function formatTransferCurrencyValues() {
    var adminAmount = document.getElementById("adminAmount");
    var amountNumeric = document.getElementById("vehicleRegistration");
    var transferFee = document.getElementById("transferFee");
    var notificationCharge = document.getElementById("notificationCharge");
    var totalAmountRcvd = document.getElementById("totalAmountRcvd");
    var payOutAmt = document.getElementById("payOutAmt");

    adminAmount.value = formatCurrency(adminAmount.value);
    amountNumeric.value = formatCurrency(amountNumeric.value);
    transferFee.value = formatCurrency(transferFee.value);
    notificationCharge.value = formatCurrency(notificationCharge.value);
    totalAmountRcvd.value = formatCurrency(totalAmountRcvd.value);
    payOutAmt.value = formatCurrency(payOutAmt.value);
}


function updateNotificationCharge(charge) {
    var notifyRcptBySMS = document.getElementById("notifyRcptBySMS");
    var notifySndrBySMS = document.getElementById("notifySndrBySMS");
    var count = 0;
    if (notifyRcptBySMS.checked) {
        count++;

    }
    if (notifySndrBySMS.checked) {
        count++;
    }
    document.getElementById("notificationCharge").value = charge * count;
    //now update charges
    computeTransactionAmounts('amountNumeric');
}

function formatWithComma(number) {
    var formattedNumberString = (number % 1000).toString();
    var x = parseInt(number / 1000);
    while (x > 0) {
        formattedNumberString = x % 1000 + ',' + formattedNumberString;
        x = parseInt(x / 1000);
    }
    return formattedNumberString;
}

function printTransfer() {
    var frame = window.top.document.getElementById("contentFrame");
    frame.print();
}

var strAlphaNumeric = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
var strAlpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz";
var strNumeric = "0123456789";

function validate_checkAlphaNum(checkStr, custom) {
    var Valid = true;
    strAlphaNumeric += custom;
    for (i = 0; i < checkStr.length; i++) {
        ch = checkStr.charAt(i);
        for (j = 0; j < strAlphaNumeric.length; j++)
            if (ch === strAlphaNumeric.charAt(j)) break;
        if (j === strAlphaNumeric.length) {
            Valid = false;
            break;
        }
    }
    return Valid;
}

/**************************************************/
//Function Description:  RESTRICTS NONE NUMERIC VALUES fields.
/**************************************************/
function validateCurrency(fld) {

    var isNS4 = (navigator.appName === "Netscape") ? 1 : 0;
    if (isNS4)
        return false;
    if ((event.keyCode < 45 || event.keyCode > 57) && (event.keyCode !== 36 && event.keyCode !== 44)) {
        event.returnValue = false;
    } else {
        if ((event.which < 45 || event.which > 57) && (event.which !== 36 && event.which !== 44)) {
            return false;
        }
    }
}

/**************************************************/
//Function format currency fields
/**************************************************/
function formatCurrency(num) {

    num = num.toString().replace(/\$|\,/g, '');
    if (isNaN(num))
        num = "0";
    sign = (num === (num = Math.abs(num)));
    num = Math.floor(num * 100 + 0.50000000001);
    cents = num % 100;
    num = Math.floor(num / 100).toString();
    if (cents < 10)
        cents = "0" + cents;
    for (var i = 0; i < Math.floor((num.length - (1 + i)) / 3); i++)
        num = num.substring(0, num.length - (4 * i + 3)) + ',' +
            num.substring(num.length - (4 * i + 3));
    //return (((sign)?'':'-') + num + '.' + cents);
    //ignore cents
    return (((sign) ? '' : '-') + num);
}

function unformatCurrency(fieldValue) {

    var returnValue = fieldValue;

    var replace = '';
    returnValue = fieldValue.replace(/,/g, replace);

    return returnValue;
}

/*****************************************************/
function validate_checkAlpha(checkStr, custom) {
    var Valid = true;
    strAlpha += custom;
    for (i = 0; i < checkStr.length; i++) {
        ch = checkStr.charAt(i);
        for (j = 0; j < strAlpha.length; j++)
            if (ch === strAlpha.charAt(j)) break;
        if (j === strAlpha.length) {
            Valid = false;
            break;
        }
    }
    return Valid;
}

/**************************************************/
//Function Description:  RESTRICTS NONE NUMERIC VALUES fields.
/**************************************************/
function ensureNumeric(fld) {


    var isNS4 = (navigator.appName === "Netscape") ? 1 : 0;
    if (isNS4)
        return false;
    if ((event.keyCode < 45 || event.keyCode > 57) && (event.keyCode !== 32)) {
        event.returnValue = false;
    } else {
        if ((event.which < 45 || event.which > 57) && (event.which !== 32)) {
            return false;
        } else {
            var decimalAmount = fld.value;
            if (!isEmpty(decimalAmount)) {
                var splitAmount = decimalAmount.split('.');
                if (splitAmount.length > 1) {
                    var decValue = splitAmount[1];
                    if (!isEmpty(decValue)) {
                        if (decValue.length > 1) {
                            return false;
                        }
                    }
                }
            }
        }
    }

}

/**************************************************/
//Function Description:  RESTRICTS NON ALPHA-NUMERIC VALUES fields.
/**************************************************/
function ensureAlphaNumeric(fld) {

    var isNS4 = (navigator.appName === "Netscape") ? 1 : 0;
    if (isNS4)
        return false;

    //check for non numerals first
    if ((event.keyCode < 45 || event.keyCode > 57) && (event.keyCode > 32 && (event.keyCode < 65 || event.keyCode > 90) &&
        (event.keyCode < 97 || event.keyCode > 122))) {
        event.returnValue = false;
    } else {
        if ((event.which < 45 || event.which > 57) && (event.which > 32 && (event.which < 65 || event.which > 90) &&
            (event.which < 97 || event.which > 122))) {
            return false;
        }
    }


}

/**************************************************/


/**************************************************/
//Function Description:  RESTRICTS NON ALPHA VALUES fields.
/**************************************************/
function ensureAlpha(fld) {

    var isNS4 = (navigator.appName === "Netscape") ? 1 : 0;
    if (isNS4)
        return false;

    //check for non numerals first
    if (event.keyCode > 32 && (event.keyCode < 65 || event.keyCode > 90) &&
        (event.keyCode < 97 || event.keyCode > 122)) {
        event.returnValue = false;
    } else {
        if (event.which > 32 && (event.which < 65 || event.which > 90) &&
            (event.which < 97 || event.which > 122)) {
            return false;
        }
    }


}

/**************************************************/

function removeSelectionOptions(selectbox) {
    var i;
    for(i = selectbox.options.length - 1 ; i >= 0 ; i--)
    {
        selectbox.remove(i);
    }
}

function validate_checkNumeric(checkStr, custom) {
    var Valid = true;
    strNumeric += custom;
    for (i = 0; i < checkStr.length; i++) {
        ch = checkStr.charAt(i);
        for (j = 0; j < strNumeric.length; j++)
            if (ch === strNumeric.charAt(j)) break;
        if (j === strNumeric.length) {
            Valid = false;
            break;
        }
    }
    return Valid;
}

function checkEmail(checkStr) {
    if (/^\w+([\.-]?\w+)*@\w+([\.-]?\w+)*(\.\w{2,3})+$/.test(checkStr)) {
        return (true)
    }
    return (false)
}

function isEmpty(str) {
    if (str == null || str === "")
        return true;
    return false;
}

function trim(str) {
    while (str.charAt(str.length - 1) === " ")
        str = str.substring(0, str.length - 1);
    while (str.charAt(0) === " ")
        str = str.substring(1, str.length);
    return str;
}

function trimAll(str) {
    if (str != null) {
        while (str.length > 0 && "\n\r\t ".indexOf(str.charAtr(str.length - 1)) !== -1)
            str = str.substring(0, str.length - 1);
        while (str.length > 0 && "\n\r\t ".indexOf(str.charAt(0)) !== -1)
            str = str.substring(1, str.length);
    }

    return str;
}

// Return a new string without leading and trailing whitespace
// Double spaces within the string are removed as well
String.prototype.trimAll =
    function () {
        return this.replace(/^\s+|(\s+(?!\S))/mg, "");
    };

// Return a new string without leading whitespace
String.prototype.trimLeft =
    function () {
        return this.replace(/^\s+/, "");
    };

// Return a new string without trailing whitespace
String.prototype.trimRight =
    function () {
        return this.replace(/\s+$/, "");
    };

function isValidPhoneNumber(str) {
    var phonePattern = "0123456789( )-x";
    var i = 0;
    do
    {
        var pos = 0;
        for (var j = 0; j < pattern.length; j++) {
            if (str.charAt(i) === phonePattern.charAt(j)) {
                pos = 1;
                break;
            }
            i++;
        }
    } while (pos === 1 && i < str.length);
    if (pos === 0)
        return false;
    return true;
}

function makePhone(formName, elementName, phoneValue, elementClass, tabIndex1, tabIndex2, tabIndex3) {
    var correctMe = "";
    //phoneValue="0966.601.973";
    var fieldClass = "";
    if (elementClass == null || elementClass.length === 0) {
        fieldClass = 'textfield_effect';
    } else {
        fieldClass = elementClass;
    }

    var tempFunction = "document." + formName + "." + elementName + ".value=document." + formName + "." + elementName + "1.value+document." + formName + "." + elementName + "2.value+document." + formName + "." + elementName + "3.value;if(document." + formName + "." + elementName + "1.value.length<1 && document." + formName + "." + elementName + "2.value.length<1 && document." + formName + "." + elementName + "3.value.length<1){document." + formName + "." + elementName + ".value=\'\';}";
    document.write('<INPUT TABINDEX=' + tabIndex1 + ' TYPE="TEXT" MAXLENGTH="4" NAME="' + elementName + '1" SIZE="4" CLASS="' + fieldClass + '" onfocus="highlight(event);" onkeypress="return ensureNumeric(this);" onKeyup="' + tempFunction + 'if(this.value.length==4){document.' + formName + '.' + elementName + '2.focus();}"> ');
    document.write('<INPUT TABINDEX=' + tabIndex2 + ' TYPE="TEXT" MAXLENGTH="3" NAME="' + elementName + '2" SIZE="3" CLASS="' + fieldClass + '" onfocus="highlight(event);" onkeypress="return ensureNumeric(this);" onKeyup="' + tempFunction + 'if(this.value.length==3){document.' + formName + '.' + elementName + '3.focus();}"> ');
    document.write('<INPUT TABINDEX=' + tabIndex3 + ' TYPE="TEXT" MAXLENGTH="3" NAME="' + elementName + '3" SIZE="3" CLASS="' + fieldClass + '" onfocus="highlight(event);" onkeypress="return ensureNumeric(this);" onKeyup="' + tempFunction + '">');
    document.write('<INPUT TYPE="HIDDEN" NAME="' + elementName + '" ID="' + elementName + '" >');

    //try to format the value;
    var normSplit;
    if (phoneValue != null && phoneValue !== "" && phoneValue !== " ") {
        normSplit = phoneValue.split("-");
        if (normSplit.length === 3 && phoneValue.length === 12) {
            eval("document." + formName + "." + elementName + ".value='" + phoneValue + "';");
            eval("document." + formName + "." + elementName + "1.value='" + normSplit[0] + "';");
            eval("document." + formName + "." + elementName + "2.value='" + normSplit[1] + "';");
            eval("document." + formName + "." + elementName + "3.value='" + normSplit[2] + "';");
        }

        //Second way of formatting (xxx)xxx-xxxx;
        else if (phoneValue.indexOf(")") >= 0 && normSplit.length === 2 && phoneValue.length >= 10) {
            sp1 = normSplit[0].split(")");
            sp2 = sp1[0].split("(");
            eval("document." + formName + "." + elementName + ".value='" + sp2[1] + "-" + sp1[1] + "-" + normSplit[1] + "';");
            eval("document." + formName + "." + elementName + "1.value='" + sp2[1] + "';");
            eval("document." + formName + "." + elementName + "2.value='" + sp1[1] + "';");
            eval("document." + formName + "." + elementName + "3.value='" + normSplit[1] + "';");
        }

        //third way of formatting (xxx)xxxxxx
        else if (phoneValue.indexOf(")") >= 0 && normSplit.length < 2 && phoneValue.length >= 10) {
            sp1 = normSplit[0].split(")");
            sp2 = sp1[0].split("(");
            sp3 = sp1[1].split("");
            eval("document." + formName + "." + elementName + ".value='" + sp2[1] + "-" + sp3[0] + sp3[1] + sp3[2] + "-" + sp3[3] + sp3[4] + sp3[5] + sp3[6] + "';");
            eval("document." + formName + "." + elementName + "1.value='" + sp2[1] + "';");
            eval("document." + formName + "." + elementName + "2.value='" + sp3[0] + sp3[1] + sp3[2] + "';");
            eval("document." + formName + "." + elementName + "3.value='" + sp3[3] + sp3[4] + sp3[5] + sp3[6] + "';");
        }

        //fourth way of formatting xxxxxxxxx
        else if (phoneValue.indexOf(")") < 0 && normSplit.length < 2 && phoneValue.length < 10) {
            sp3 = normSplit[0].split("");
            eval("document." + formName + "." + elementName + ".value='" + sp3[0] + sp3[1] + sp3[2] + sp3[3] + "-" + sp3[4] + sp3[5] + sp3[6] + "-" + sp3[7] + sp3[8] + sp3[9] + "';");
            eval("document." + formName + "." + elementName + "1.value='" + sp3[0] + sp3[1] + sp3[2] + sp3[3] + "';");
            eval("document." + formName + "." + elementName + "2.value='" + sp3[4] + sp3[5] + sp3[6] + "';");
            eval("document." + formName + "." + elementName + "3.value='" + sp3[7] + sp3[8] + sp3[9] + "';");
        }
        else {
            var t = 0;
            while (t < 100) {
                correctMe = prompt("The phone number value for the entry field: " + elementName + "\nis not formatted correctly. Use xxx-xxx-xxxx", phoneValue);
                if (correctMe != null) {
                    eval("document." + formName + "." + elementName + ".value='" + correctMe + "';");
                    normSplit2 = correctMe.split("-");
                    eval("document." + formName + "." + elementName + "1.value='" + normSplit2[0] + "';");
                    eval("document." + formName + "." + elementName + "2.value='" + normSplit2[1] + "';");
                    eval("document." + formName + "." + elementName + "3.value='" + normSplit2[2] + "';");
                    break;
                }
                t++;
            }
        }
    }

}

function restrictIllegalChars(myfield) {
    //myfield.value = myfield.value.replace(/([^a-z0-9]+)/gi, '');
    //myfield.value = myfield.value.replace(/[|&;$%@"<>()+,]/g, "");
}

// create as many regular expressions here as you need:
var digitsOnly = /[1234567890]/g;
var integerOnly = /[0-9\.]/g;
var alphaOnly = /[A-Z]/g;
var alphaNumericOnly = /[A-Z][1234567890]/g;

function restrictToAlphaNumericUpper(myfield) {
    myfield.value = myfield.value.toUpperCase().replace(/([^0-9A-Z\/])/g, "");
}

/**
 * capitalizes first letter of each word.
 * @param obj
 */
function capitalize(obj) {
    var val = obj.value;
    var newVal = '';
    val = val.split(' ');
    for (var c = 0; c < val.length; c++) {
        newVal += val[c].substring(0, 1).toUpperCase() +
            val[c].substring(1, val[c].length) + ' ';
    }
    obj.value = newVal;
}

/**
 * capitalize the entire value brought in
 * @param obj
 */
function capitalizeAll(obj) {
    if (obj) {
        if (obj.value) {
            obj.value = obj.value.toLocaleUpperCase();
        }
    }
}

/**
 * Capitalize the first letter of the first word
 * @param obj
 */
function capitalizeFirstWord(obj) {
    var val = obj.value;
    var newVal = '';
    if (val.length > 0) {
        //get the last character of the phrase
        newVal = val.substr(0, 1).toUpperCase();
        //now remove the first character by taking everything except first
        val = val.substr(1, val.length);
        //then merge them both
        newVal = newVal + val;
        obj.value = newVal;
    }
}

/**
 * Makes sure the last character of a phrase is a question mark.
 * @param obj - the onject that contains the phrase in question
 */
function ensurePhraseIsQuestion(obj) {
    var val = obj.value;
    if (val.length > 0) {
        var newVal = '';
        //get the last character of the phrase
        newVal = val.substr(val.length - 1, val.length);
        if (newVal !== '?') {
            newVal = val + '?';
            obj.value = newVal;
        }
    }
}

function ensurePhraseHasPeriod(obj) {
    var val = obj.value;
    if (val.length > 0) {
        var newVal = '';
        //get the last character of the phrase
        newVal = val.substr(val.length - 1, val.length);
        if (newVal !== '.') {
            newVal = val + '.';
            obj.value = newVal;
        }
    }
}

/*The following script highlights a field's background once highlighted*/
var highlightcolor = "#FFCC33";
var ns6 = document.getElementById && !document.all;
var previous = '';
var eventobj;
var intended = /INPUT|TEXTAREA|SELECT|OPTION/;

function checkel(which) {
    if (which.style && intended.test(which.tagName)) {
        if (ns6 && eventobj.nodeType === 3)
            eventobj = eventobj.parentNode.parentNode;
        return true;
    }
    else
        return false;
}

function highlight(e) {
    eventobj = ns6 ? e.target : event.srcElement;
    if (previous !== '') {
        if (checkel(previous))
            previous.style.backgroundColor = '';
        previous = eventobj;
        if (checkel(eventobj))
            eventobj.style.backgroundColor = highlightcolor;
    }
    else {
        if (checkel(eventobj))
            eventobj.style.backgroundColor = highlightcolor;
        previous = eventobj;
    }
}


/**
 * Shifts the element by one pixel when called
 * @param el
 */
function buttonDown(el) {
    if (el) {
        el.style.position = "relative";
        el.style.top = "1px";
        el.style.left = "1px";
    }
}

/**
 * Shifts the element to zero when called
 * @param el
 */
function buttonUp(el) {
    if (el) {
        el.style.position = "relative";
        el.style.top = "0px";
        el.style.left = "0px";
    }
}


/*End highlighting code*/

function roundNumber(num, dec) {
    /* var result = Math.round(num*Math.pow(10,dec))/Math.pow(10,dec);

     return result;*/

    var newNum = parseFloat(num);
    return newNum.toFixed(dec);

}





