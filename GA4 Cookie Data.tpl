___INFO___

{
  "type": "MACRO",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "GA4 Cookie Data",
  "description": "Variável que retorna o client ID, session ID, session number e measurement ID.",
  "containerContexts": [
    "WEB"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "TEXT",
    "name": "cookieMeasurementId",
    "displayName": "GA4 Measurement ID",
    "simpleValueType": true,
    "valueValidators": [
      {
        "type": "NON_EMPTY"
      }
    ],
    "valueHint": "G-3RYKQ4MBLH",
    "help": "Valor do measurement ID do fluxo de dados do GA4. Lembrando que os cookies _ga e _ga_XXXX são consultados somente se estiverem no mesmo domínio do site."
  },
  {
    "type": "RADIO",
    "name": "options",
    "displayName": "Retornar dados como:",
    "radioItems": [
      {
        "value": "obj",
        "displayValue": "Objeto"
      },
      {
        "value": "ind",
        "displayValue": "Individual"
      }
    ],
    "simpleValueType": true,
    "help": "Define como o valor sera retornado. \nA opção \"Objeto\", retorna como { client_id: xxx, session_id: yyy, measurement_id: G-XXX, session_number: zzz}. \nA opção \"Individual\" retorna apenas o valor escolhido."
  },
  {
    "type": "GROUP",
    "name": "object",
    "displayName": "Data",
    "groupStyle": "NO_ZIPPY",
    "subParams": [
      {
        "type": "LABEL",
        "name": "label1",
        "displayName": "Os dados são retornados em formato de objeto. Por exemplo, se quiser utilizar o Client ID e Session ID, a variável terá que ser configurada como: {{variável}}.client_id e {{variável}}.session_id"
      },
      {
        "type": "CHECKBOX",
        "name": "objClientId",
        "checkboxText": "Client ID",
        "simpleValueType": true,
        "help": "Retorna o valor no parâmetro \"client_id\""
      },
      {
        "type": "CHECKBOX",
        "name": "objMeasurementId",
        "checkboxText": "Measurement ID",
        "simpleValueType": true,
        "help": "Retorna o valor no parâmetro \"measurement_id\""
      },
      {
        "type": "CHECKBOX",
        "name": "objSessionId",
        "checkboxText": "Session ID",
        "simpleValueType": true,
        "help": "Retorna o valor no parâmetro \"session_id\""
      },
      {
        "type": "CHECKBOX",
        "name": "objSessionNumber",
        "checkboxText": "Session Number",
        "simpleValueType": true,
        "help": "Retorna o valor no parâmetro \"session_number\""
      }
    ],
    "help": "Valores retornados dos cookies.",
    "enablingConditions": [
      {
        "paramName": "options",
        "paramValue": "obj",
        "type": "EQUALS"
      }
    ]
  },
  {
    "type": "GROUP",
    "name": "individual",
    "displayName": "Data",
    "groupStyle": "NO_ZIPPY",
    "subParams": [
      {
        "type": "LABEL",
        "name": "label2",
        "displayName": "O dado será retornado em formato de string, sem a necessidade de utilizar como objeto."
      },
      {
        "type": "RADIO",
        "name": "indOptions",
        "displayName": "",
        "radioItems": [
          {
            "value": "client_id",
            "displayValue": "Client ID",
            "help": ""
          },
          {
            "value": "measurement_id",
            "displayValue": "Measurement ID",
            "help": ""
          },
          {
            "value": "session_id",
            "displayValue": "Session ID",
            "help": ""
          },
          {
            "value": "session_number",
            "displayValue": "Session Number",
            "help": ""
          }
        ],
        "simpleValueType": true,
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          }
        ]
      }
    ],
    "enablingConditions": [
      {
        "paramName": "options",
        "paramValue": "ind",
        "type": "EQUALS"
      }
    ],
    "help": "Valores retornados dos cookies."
  }
]


___SANDBOXED_JS_FOR_WEB_TEMPLATE___

const log = require('logToConsole');
const readAnalyticsStorage = require('readAnalyticsStorage');

log('data =', data);

const cookieMeasurementId = data.cookieMeasurementId;
const options = data.options;
const cookieObj = readAnalyticsStorage();
const session = cookieObj.sessions.filter((o)=>{ return o.measurement_id == cookieMeasurementId;});

if(session.length > 0){
  if(options == 'obj'){
    log('OBJ ==>> ');
    const clientId = data.objClientId;
    const measurementId = data.objMeasurementId;
    const sessionId = data.objSessionId;
    const sessionNumber = data.objSessionNumber;

    const checkbox = [
      {
        key: 'client_id',
        value: clientId
      },
      {
        key: 'measurement_id',
        value: measurementId
      },
      {
        key: 'session_id',
        value: sessionId
      },
      {
        key: 'session_number',
        value: sessionNumber
      },
    ];

    const filled = checkbox.filter((p) => { return p.value == true;});

    if(filled.length == 0){ 
      return undefined; 
    } else {
      log('cookieObj ==>> ', cookieObj);
      log("SESSION ===>>> ", session);
      var properties = {};
      filled.forEach((p)=>{ 
        if(p.key == 'client_id'){
          properties.client_id = cookieObj.client_id;
        } else {
          properties[p.key] = session[0][p.key];
        }
      });

      log('PROPERTIES ==>> ', properties);
      return properties;
    }
  } else {
    log('IND ==>> ');
    const checkbox = data.indOptions;
    if(checkbox == 'client_id'){
      log('COOKIEOBJ CLIENT ID ==>> ', cookieObj[checkbox]);
      return cookieObj[checkbox];
    } else {
      log('SESSION OTHER ==>> ', session[0][checkbox]);
      return session[0][checkbox];
    }
  }
}
return undefined;


___WEB_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "logging",
        "versionId": "1"
      },
      "param": [
        {
          "key": "environments",
          "value": {
            "type": 1,
            "string": "debug"
          }
        }
      ]
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "read_analytics_storage",
        "versionId": "1"
      },
      "param": []
    },
    "isRequired": true
  }
]


___TESTS___

scenarios: []


___NOTES___

Created on 09/01/2026, 17:37:10


