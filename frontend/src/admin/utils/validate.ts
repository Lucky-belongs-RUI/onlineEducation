export function isEmail(s: string): boolean {
  return /^([a-zA-Z0-9_-])+@([a-zA-Z0-9_-])+((.[a-zA-Z0-9_-]{2,3}){1,2})$/.test(s)
}

export function isMobile(s: string): boolean {
  return /^1[3456789]\d{9}$/.test(s)
}

export function isPhone(s: string): boolean {
  return /^([0-9]{3,4}-)?[0-9]{7,8}$/.test(s)
}

export function isURL(s: string): boolean {
  return /^http[s]?:\/\/.*/.test(s)
}

export function isNumber(s: string): boolean {
  return /(^-?[+-]?([0-9]*\.?[0-9]+|[0-9]+\.?[0-9]*)([eE][+-]?[0-9]+)?$)|(^$)/.test(s)
}

export function isIntNumer(s: string): boolean {
  return /(^-?\d+$)|(^$)/.test(s)
}

export function checkIdCard(idcard: string): boolean {
  const reg = /(^\d{15}$)|(^\d{18}$)|(^\d{17}(\d|X|x)$)/
  return reg.test(idcard)
}
