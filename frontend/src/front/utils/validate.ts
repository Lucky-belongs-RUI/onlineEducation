type Cb = (e?: Error) => void

const validate = {
  isEmail2(s: string) {
    return /^([a-zA-Z0-9_-])+@([a-zA-Z0-9_-])+((.[a-zA-Z0-9_-]{2,3}){1,2})$/.test(s)
  },
  isEmail(_rule: any, value: string, callback: Cb) {
    const reg = /^([a-zA-Z0-9_-])+@([a-zA-Z0-9_-])+((.[a-zA-Z0-9_-]{2,3}){1,2})$/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的邮箱'))
    else callback()
  },
  isEmailNotNull(_rule: any, value: string, callback: Cb) {
    const reg = /^([a-zA-Z0-9_-])+@([a-zA-Z0-9_-])+((.[a-zA-Z0-9_-]{2,3}){1,2})$/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的邮箱'))
    else if (!value) callback(new Error('请输入邮箱'))
    else callback()
  },
  isMobile2(s: string) {
    return /^1[3456789]\d{9}$/.test(s)
  },
  isMobile(_rule: any, value: string, callback: Cb) {
    const reg = /^1[3456789]\d{9}$/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的手机号码'))
    else callback()
  },
  isMobileNotNull(_rule: any, value: string, callback: Cb) {
    const reg = /^1[3456789]\d{9}$/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的手机号码'))
    else if (!value) callback(new Error('请输入手机号码'))
    else callback()
  },
  isPhone(_rule: any, value: string, callback: Cb) {
    const reg = /^([0-9]{3,4}-)?[0-9]{7,8}$/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的电话号码'))
    else callback()
  },
  isPhone2(s: string) {
    return /^([0-9]{3,4}-)?[0-9]{7,8}$/.test(s)
  },
  isPhoneNotNull(_rule: any, value: string, callback: Cb) {
    const reg = /^([0-9]{3,4}-)?[0-9]{7,8}$/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的电话号码'))
    else if (!value) callback(new Error('请输入电话号码'))
    else callback()
  },
  isURL(_rule: any, value: string, callback: Cb) {
    const reg = /^http[s]?:\/\/.*/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的URL地址'))
    else callback()
  },
  isURL2(s: string) {
    return /^http[s]?:\/\/.*/.test(s)
  },
  isURLNotNull(_rule: any, value: string, callback: Cb) {
    const reg = /^http[s]?:\/\/.*/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的URL地址'))
    else if (!value) callback(new Error('请输入地址'))
    else callback()
  },
  isNumber(_rule: any, value: string, callback: Cb) {
    const reg = /(^-?[+-]?([0-9]*\.?[0-9]+|[0-9]+\.?[0-9]*)([eE][+-]?[0-9]+)?$)|(^$)/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的数字'))
    else callback()
  },
  isNumber2(s: string) {
    return /(^-?[+-]?([0-9]*\.?[0-9]+|[0-9]+\.?[0-9]*)([eE][+-]?[0-9]+)?$)|(^$)/.test(s)
  },
  isNumberNotNull(_rule: any, value: string, callback: Cb) {
    const reg = /(^-?[+-]?([0-9]*\.?[0-9]+|[0-9]+\.?[0-9]*)([eE][+-]?[0-9]+)?$)|(^$)/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的数字'))
    else if (!value) callback(new Error('请输入数字'))
    else callback()
  },
  isIntNumer(_rule: any, value: string, callback: Cb) {
    const reg = /(^-?\d+$)|(^$)/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的整数'))
    else callback()
  },
  isIntNumer2(s: string) {
    return /(^-?\d+$)|(^$)/.test(s)
  },
  isIntNumerNotNull(_rule: any, value: string, callback: Cb) {
    const reg = /(^-?\d+$)|(^$)/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的整数'))
    else if (!value) callback(new Error('请输入整数'))
    else callback()
  },
  isIdCard(_rule: any, value: string, callback: Cb) {
    const reg = /(^\d{15}$)|(^\d{18}$)|(^\d{17}(\d|X|x)$)/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的身份证'))
    else callback()
  },
  isIdCard2(idcard: string) {
    const regIdCard = /(^\d{15}$)|(^\d{18}$)|(^\d{17}(\d|X|x)$)/
    return regIdCard.test(idcard)
  },
  isIdCardNotNull(_rule: any, value: string, callback: Cb) {
    const reg = /(^\d{15}$)|(^\d{18}$)|(^\d{17}(\d|X|x)$)/
    if (value && reg.test(value) === false) callback(new Error('请输入正确的身份证'))
    else if (!value) callback(new Error('请输入身份证'))
    else callback()
  }
}

export default validate
