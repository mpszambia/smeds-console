function newWindow(page, name, w, h, toolbar, scrollbars, location, statusbar, menubar, resizable, modal) {
    var settings;
    var winl = 0;
    var wint = 0;
    if (screen.width) {
        var winl = (screen.width - w) / 2;
        var wint = (screen.height - h) / 2;
    }

    if (winl < 0)
        winl = 0;
    if (wint < 0)
        wint = 0;
    settings = 'height=' + h + ',';
    settings += 'width=' + w + ',';
    settings += 'top=' + wint + ',';
    settings += 'left=' + winl + ',';
    settings += 'toolbar=' + toolbar + ',';
    settings += 'scrollbars=' + scrollbars + ',';
    settings += 'location=' + location + ',';
    settings += 'statusbar=' + statusbar + ',';
    settings += 'menubar=' + menubar + ',';
    settings += 'resizable=' + resizable;
    win = window.open(page, name, settings);
    win.window.focus();
}


function sbtext(message) {
    window.status = message;
}

function rowHover(baseID, idNum) {
    eval("document.all." + baseID + idNum + ".style.background='#e3e3e3';");
}

function rowUnhover(baseID, idNum) {
    eval("document.all." + baseID + idNum + ".style.background='#F0F0F0';");
}

function replaceAll(strChk, strFind, strReplace) {
    var strOut = strChk;
    while (strOut.indexOf(strFind) > -1) {
        strOut = strOut.replace(strFind, strReplace);
    }
    return strOut;
}

function decodeErrorMessage(message) {
    var strOut = message;
    strOut = replaceAll(strOut, "@br@", "\n");
    strOut = replaceAll(strOut, "@quote@", "'");
    return strOut;
}

function decryptPropName(str) {
    str = replaceAll(str, "_YXZ_", " ");
    str = replaceAll(str, "_ZZTX_", "\"");
    str = replaceAll(str, "_TZTX_", "\'");
    return str;
}

function vsSetCookie(name, value, days) {
    var expires = "";
    if (days) {
        var d = new Date();
        d.setTime(d.getTime() + days * 24 * 60 * 60 * 1000);
        expires = "; expires=" + d.toGMTString();
    }
    document.cookie = name + "=" + value + expires + "; path=/";
};

function vsGetCookie(name) {
    var re = new RegExp("(\;|^)[^;]*(" + name + ")\=([^;]*)(;|$)");
    var res = re.exec(document.cookie);
    return res != null ? res[3] : null;
};

function vsRemoveCookie(name) {
    vsSetCookie(name, "", -1);
};


/*
 Client side JavaScript object for tokenization of a string.
 Best used for something as simple as a comma separated record of values.

 Sample usage:

 <script type="text/javascript" language="javascript" src="../lib/stringTokenizer.js"></script>
 <script type="text/javascript" language="javascript">

 var separator = ",";
 var names = "one,two,three";

 var tokenizer = new StringTokenizer (names, separator);

 while (tokenizer.hasMoreTokens())
 {
 document.write("<p>Name " + tokenizer.nextToken() + "</p>");
 }  // end while

 </script>

 Edited 27/09/2004 11:26AM
 Added a trim function and fixed a few "this"
 references that were not there and should have
 been.


 */



/*
 Constructor.
 Split up a material string based upon the separator.

 Param    -  material, the String to be split up.
 Param    -  separator, the String to look for within material. Should be
 something like "," or ".", not a regular expression.

 */
function StringTokenizer(material, separator) {
    // Attributes.
    this.material = material;
    this.separator = separator;

    // Operations.
    this.getTokens = getTokens;
    this.nextToken = nextToken;
    this.countTokens = countTokens;
    this.hasMoreTokens = hasMoreTokens;
    this.tokensReturned = tokensReturned;

    // Initialisation code.
    this.tokens = this.getTokens();
    this.tokensReturned = 0;

}  // end constructor


/*
 Go through material, putting each token into a new array.

 Return      - the array with all the tokens in it.
 */
function getTokens() {
    // Create array of tokens.
    var tokens = new Array();
    var nextToken;

    // If no separators found, single token is the material string itself.
    if (this.material.indexOf(this.separator) < 0) {
        tokens [0] = this.material;
        return tokens;
    }  // end if

    // Establish initial start and end positions of the first token.
    start = 0;
    end = this.material.indexOf(this.separator, start);

    // Counter for how many tokens were found.
    var counter = 0;

    // Go through material, token at a time.
    while (this.material.length - start > 1) {
        nextToken = this.material.substring(start, end);
        start = end + 1;
        if (this.material.indexOf(this.separator, start + 1) < 0) {
            end = this.material.length;
        }  // end if
        else {
            end = this.material.indexOf(this.separator, start + 1);
        }  // end else

        tokens [counter] = trim(nextToken);

        counter++;
    }   // end if

    // Return the initialised array.
    return tokens;


}  // end getTokens function


/*
 Return a count of the number of tokens in the material.

 Return      - int number of tokens in material.
 */
function countTokens() {
    return this.tokens.length;
}  // end countTokens function


/*
 Get next token in material.

 Return      - next token in material.
 */
function nextToken() {

    if (this.tokensReturned >= this.tokens.length) {
        return null;
    }  // end if
    else {
        var returnToken = this.tokens [this.tokensReturned];
        this.tokensReturned++;
        return returnToken;
    }  // end else

}  // end nextToken function


/*
 Tests if there are more tokens available from this tokenizer's string. If
 this method returns true, then a subsequent call to nextToken
 will successfully return a token.

 Return      true if more tokens, false otherwise.
 */
function hasMoreTokens() {
    if (this.tokensReturned < this.tokens.length) {
        return true;
    }  // end if
    else {
        return false;
    }  // end else
}  // end hasMoreTokens function

function tokensReturned() {
    return this.tokensReturned;
}  // end tokensReturned function


function trim(strToTrim) {
    return(strToTrim.replace(/^\s+|\s+$/g, ''));
}  // end trim function


