import eqtime from 'astronomia/eqtime'
import julian from 'astronomia/julian'
import planetposition from 'astronomia/planetposition'
import vsop87Bearth from 'astronomia/data/vsop87Bearth'
import { Lunar } from 'lunar-javascript'

export type Gender = 'male' | 'female'

export interface BaziInput {
  name?: string
  birthDate: string
  birthTime: string
  gender: Gender
  city: string
}

interface HiddenStem {
  stem: string
  weight: number
}

interface Pillar {
  label: string
  stem: string
  branch: string
  hiddenStems: HiddenStem[]
  tenGod: string
  naYin: string
}

export interface BaziResult {
  birthInfo: {
    name: string
    city: string
    lng: number
    lat: number
    localDateTime: string
    trueSolarDateTime: string
    timeOffsetMinutes: number
    cityMatched: boolean
    cityMatchedName: string
  }
  pillars: {
    year: Pillar
    month: Pillar
    day: Pillar
    hour: Pillar
  }
  fiveElements: {
    raw: Record<ElementName, number>
    adjusted: Record<ElementName, number>
    strongest: ElementName
    weakest: ElementName
    missing: ElementName[]
  }
  dayMaster: {
    stem: string
    element: ElementName
    strength: 'strong' | 'weak' | 'balanced'
    personality: string
    pattern: string
  }
  favorable: {
    yongShen: ElementName[]
    xiShen: ElementName[]
    jiShen: ElementName[]
    luckyColors: string[]
    luckyDirection: string
  }
  majorFortuneCycles: {
    direction: 'forward' | 'reverse'
    startAge: number
    cycles: FortuneCycle[]
    timeline: string[]
    display: FortuneCycleDisplayResult
  }
  branchInteractions: string[]
}

interface FortuneCycleDisplay {
  yearRange: string
  ageRange: string
  detailedAgeRange: string
  pillar: string
  element: string
  label: string
  displayAgeStart: number
  displayAgeEnd: number
  isCurrent: boolean
}

interface FortuneCycleDisplayResult {
  rawCycles: FortuneCycle[]
  displayCycles: FortuneCycleDisplay[]
  currentCycle: FortuneCycle | null
}

interface FortuneCycle {
  ageStart: number
  ageEnd: number
  startYear: number
  endYear: number
  pillar: string
  stem: string
  branch: string
  element: string
}

interface StemWeight {
  stemIndex: number
  weight: number
}

interface LuckyAttrs {
  colors: string[]
  direction: string
}

interface CityCoord {
  name: string
  lng: number
  lat: number
  aliases?: string[]
}

const STEMS = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'] as const
const BRANCHES = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'] as const
const ELEMENTS = ['Wood', 'Fire', 'Earth', 'Metal', 'Water'] as const

type ElementName = typeof ELEMENTS[number]

type ElementState = '旺' | '相' | '休' | '囚' | '死'

const ELEMENT_STATE_WEIGHT: Record<ElementState, number> = {
  旺: 1.6,
  相: 1.3,
  休: 1.0,
  囚: 0.7,
  死: 0.4
}

const BRANCH_ELEMENT_MAP: Record<string, ElementName> = {
  子: 'Water',
  丑: 'Earth',
  寅: 'Wood',
  卯: 'Wood',
  辰: 'Earth',
  巳: 'Fire',
  午: 'Fire',
  未: 'Earth',
  申: 'Metal',
  酉: 'Metal',
  戌: 'Earth',
  亥: 'Water'
}

const MONTH_BRANCH_ELEMENT_STATE: Record<string, Record<ElementName, ElementState>> = {
  寅: { Wood: '旺', Fire: '相', Earth: '休', Metal: '囚', Water: '死' },
  卯: { Wood: '旺', Fire: '相', Earth: '休', Metal: '囚', Water: '死' },
  辰: { Wood: '旺', Fire: '相', Earth: '休', Metal: '囚', Water: '死' },
  巳: { Wood: '死', Fire: '旺', Earth: '相', Metal: '休', Water: '囚' },
  午: { Wood: '死', Fire: '旺', Earth: '相', Metal: '休', Water: '囚' },
  未: { Wood: '死', Fire: '旺', Earth: '相', Metal: '休', Water: '囚' },
  申: { Wood: '休', Fire: '囚', Earth: '死', Metal: '旺', Water: '相' },
  酉: { Wood: '休', Fire: '囚', Earth: '死', Metal: '旺', Water: '相' },
  戌: { Wood: '休', Fire: '囚', Earth: '死', Metal: '旺', Water: '相' },
  亥: { Wood: '相', Fire: '死', Earth: '囚', Metal: '休', Water: '旺' },
  子: { Wood: '相', Fire: '死', Earth: '囚', Metal: '休', Water: '旺' },
  丑: { Wood: '相', Fire: '死', Earth: '囚', Metal: '休', Water: '旺' }
}

const DEFAULT_MONTH_BRANCH_STATE: Record<ElementName, ElementState> = {
  Wood: '旺',
  Fire: '相',
  Earth: '休',
  Metal: '囚',
  Water: '死'
}

const HIDDEN_STEMS: Record<string, StemWeight[]> = {
  子: [{ stemIndex: 9, weight: 100 }],
  丑: [{ stemIndex: 5, weight: 60 }, { stemIndex: 9, weight: 30 }, { stemIndex: 7, weight: 10 }],
  寅: [{ stemIndex: 0, weight: 60 }, { stemIndex: 2, weight: 30 }, { stemIndex: 4, weight: 10 }],
  卯: [{ stemIndex: 1, weight: 100 }],
  辰: [{ stemIndex: 4, weight: 60 }, { stemIndex: 1, weight: 30 }, { stemIndex: 9, weight: 10 }],
  巳: [{ stemIndex: 2, weight: 60 }, { stemIndex: 4, weight: 30 }, { stemIndex: 6, weight: 10 }],
  午: [{ stemIndex: 3, weight: 70 }, { stemIndex: 5, weight: 30 }],
  未: [{ stemIndex: 5, weight: 60 }, { stemIndex: 3, weight: 30 }, { stemIndex: 1, weight: 10 }],
  申: [{ stemIndex: 6, weight: 60 }, { stemIndex: 8, weight: 30 }, { stemIndex: 4, weight: 10 }],
  酉: [{ stemIndex: 7, weight: 100 }],
  戌: [{ stemIndex: 4, weight: 60 }, { stemIndex: 7, weight: 30 }, { stemIndex: 3, weight: 10 }],
  亥: [{ stemIndex: 8, weight: 70 }, { stemIndex: 0, weight: 30 }]
}

const CITY_COORDS: CityCoord[] = [
  { name: 'กรุงเทพมหานคร', lng: 100.5018, lat: 13.7563, aliases: ['กรุงเทพ', 'Bangkok', '曼谷'] },
  { name: 'เชียงใหม่', lng: 98.9931, lat: 18.7877, aliases: ['Chiang Mai', '清迈'] },
  { name: 'เชียงราย', lng: 99.8309, lat: 19.9105, aliases: ['Chiang Rai', '清莱'] },
  { name: 'แม่ฮ่องสอน', lng: 97.9654, lat: 19.3000, aliases: ['Mae Hong Son'] },
  { name: 'ลำปาง', lng: 99.4928, lat: 18.2888, aliases: ['Lampang'] },
  { name: 'ลำพูน', lng: 99.0087, lat: 18.5745, aliases: ['Lamphun'] },
  { name: 'พะเยา', lng: 99.8847, lat: 19.1665, aliases: ['Phayao'] },
  { name: 'น่าน', lng: 100.7710, lat: 18.7756, aliases: ['Nan'] },
  { name: 'แพร่', lng: 100.1412, lat: 18.1448, aliases: ['Phrae'] },
  { name: 'อุตรดิตถ์', lng: 100.0993, lat: 17.6201, aliases: ['Uttaradit'] },
  { name: 'พิษณุโลก', lng: 100.2597, lat: 16.8211, aliases: ['Phitsanulok'] },
  { name: 'สุโขทัย', lng: 99.8230, lat: 17.0056, aliases: ['Sukhothai'] },
  { name: 'ตาก', lng: 99.1259, lat: 16.8838, aliases: ['Tak'] },
  { name: 'นครสวรรค์', lng: 100.1233, lat: 15.7047, aliases: ['Nakhon Sawan'] },
  { name: 'อุทัยธานี', lng: 99.5296, lat: 15.3835, aliases: ['Uthai Thani'] },
  { name: 'กำแพงเพชร', lng: 99.5217, lat: 16.4828, aliases: ['Kamphaeng Phet'] },
  { name: 'พิจิตร', lng: 100.3490, lat: 16.4419, aliases: ['Phichit'] },
  { name: 'เพชรบูรณ์', lng: 101.1630, lat: 16.4180, aliases: ['Phetchabun'] },
  { name: 'อยุธยา', lng: 100.5689, lat: 14.3532, aliases: ['พระนครศรีอยุธยา', 'Ayutthaya'] },
  { name: 'ลพบุรี', lng: 100.6534, lat: 14.7995, aliases: ['Lopburi'] },
  { name: 'สระบุรี', lng: 100.9159, lat: 14.5289, aliases: ['Saraburi'] },
  { name: 'ชัยนาท', lng: 100.1253, lat: 15.1852, aliases: ['Chai Nat'] },
  { name: 'สิงห์บุรี', lng: 100.3967, lat: 14.8905, aliases: ['Sing Buri'] },
  { name: 'อ่างทอง', lng: 100.4536, lat: 14.5896, aliases: ['Ang Thong'] },
  { name: 'นนทบุรี', lng: 100.5147, lat: 13.8621, aliases: ['Nonthaburi'] },
  { name: 'ปทุมธานี', lng: 100.5266, lat: 14.0208, aliases: ['Pathum Thani'] },
  { name: 'นครนายก', lng: 101.2130, lat: 14.2069, aliases: ['Nakhon Nayok'] },
  { name: 'ปราจีนบุรี', lng: 101.3732, lat: 14.0485, aliases: ['Prachin Buri'] },
  { name: 'ฉะเชิงเทรา', lng: 101.0776, lat: 13.6904, aliases: ['Chachoengsao'] },
  { name: 'ชลบุรี', lng: 100.9853, lat: 13.3611, aliases: ['Chonburi'] },
  { name: 'ระยอง', lng: 101.2816, lat: 12.6823, aliases: ['Rayong'] },
  { name: 'จันทบุรี', lng: 102.1033, lat: 12.6112, aliases: ['Chanthaburi'] },
  { name: 'ตราด', lng: 102.5090, lat: 12.2429, aliases: ['Trat'] },
  { name: 'กาญจนบุรี', lng: 99.5328, lat: 14.0228, aliases: ['Kanchanaburi'] },
  { name: 'ราชบุรี', lng: 99.8171, lat: 13.5367, aliases: ['Ratchaburi'] },
  { name: 'สุพรรณบุรี', lng: 100.1217, lat: 14.4745, aliases: ['Suphan Buri'] },
  { name: 'นครปฐม', lng: 100.0622, lat: 13.8199, aliases: ['Nakhon Pathom'] },
  { name: 'สมุทรสาคร', lng: 100.2740, lat: 13.5475, aliases: ['Samut Sakhon'] },
  { name: 'สมุทรสงคราม', lng: 100.0000, lat: 13.4149, aliases: ['Samut Songkhram'] },
  { name: 'สมุทรปราการ', lng: 100.5998, lat: 13.5991, aliases: ['Samut Prakan'] },
  { name: 'เพชรบุรี', lng: 99.9447, lat: 13.1112, aliases: ['Phetchaburi'] },
  { name: 'ประจวบคีรีขันธ์', lng: 99.7990, lat: 11.8124, aliases: ['Prachuap Khiri Khan', 'หัวหิน', 'Hua Hin'] },
  { name: 'ชุมพร', lng: 99.1800, lat: 10.4930, aliases: ['Chumphon'] },
  { name: 'สุราษฎร์ธานี', lng: 99.3334, lat: 9.1401, aliases: ['Surat Thani'] },
  { name: 'นครศรีธรรมราช', lng: 99.9626, lat: 8.4304, aliases: ['Nakhon Si Thammarat'] },
  { name: 'พังงา', lng: 98.5297, lat: 8.4506, aliases: ['Phang Nga'] },
  { name: 'ภูเก็ต', lng: 98.3381, lat: 7.8804, aliases: ['Phuket', '普吉'] },
  { name: 'กระบี่', lng: 98.9063, lat: 8.0863, aliases: ['Krabi'] },
  { name: 'ตรัง', lng: 99.6114, lat: 7.5563, aliases: ['Trang'] },
  { name: 'พัทลุง', lng: 100.0740, lat: 7.6138, aliases: ['Phatthalung'] },
  { name: 'สงขลา', lng: 100.5951, lat: 7.1898, aliases: ['Songkhla', 'Hat Yai', 'หาดใหญ่'] },
  { name: 'สตูล', lng: 100.0800, lat: 6.6238, aliases: ['Satun'] },
  { name: 'ปัตตานี', lng: 101.2505, lat: 6.8695, aliases: ['Pattani'] },
  { name: 'ยะลา', lng: 101.2804, lat: 6.5411, aliases: ['Yala'] },
  { name: 'นราธิวาส', lng: 101.8253, lat: 6.4264, aliases: ['Narathiwat'] },
  { name: 'นครราชสีมา', lng: 102.0977, lat: 14.9799, aliases: ['Korat', 'Nakhon Ratchasima'] },
  { name: 'บุรีรัมย์', lng: 103.1039, lat: 14.9930, aliases: ['Buriram'] },
  { name: 'สุรินทร์', lng: 103.4937, lat: 14.8818, aliases: ['Surin'] },
  { name: 'ศรีสะเกษ', lng: 104.3294, lat: 15.1222, aliases: ['Sisaket'] },
  { name: 'อุบลราชธานี', lng: 104.8570, lat: 15.2447, aliases: ['Ubon Ratchathani'] },
  { name: 'ยโสธร', lng: 104.1453, lat: 15.7926, aliases: ['Yasothon'] },
  { name: 'อำนาจเจริญ', lng: 104.6264, lat: 15.8657, aliases: ['Amnat Charoen'] },
  { name: 'ชัยภูมิ', lng: 102.0288, lat: 15.8068, aliases: ['Chaiyaphum'] },
  { name: 'ขอนแก่น', lng: 102.8350, lat: 16.4419, aliases: ['Khon Kaen'] },
  { name: 'มหาสารคาม', lng: 103.3000, lat: 16.1840, aliases: ['Maha Sarakham'] },
  { name: 'ร้อยเอ็ด', lng: 103.6520, lat: 16.0567, aliases: ['Roi Et'] },
  { name: 'กาฬสินธุ์', lng: 103.5080, lat: 16.4322, aliases: ['Kalasin'] },
  { name: 'สกลนคร', lng: 104.1479, lat: 17.1611, aliases: ['Sakon Nakhon'] },
  { name: 'นครพนม', lng: 104.7780, lat: 17.3920, aliases: ['Nakhon Phanom'] },
  { name: 'มุกดาหาร', lng: 104.7236, lat: 16.5453, aliases: ['Mukdahan'] },
  { name: 'อุดรธานี', lng: 102.7859, lat: 17.4138, aliases: ['Udon Thani'] },
  { name: 'หนองคาย', lng: 102.7400, lat: 17.8783, aliases: ['Nong Khai'] },
  { name: 'บึงกาฬ', lng: 103.6460, lat: 18.3608, aliases: ['Bueng Kan'] },
  { name: 'เลย', lng: 101.7223, lat: 17.4860, aliases: ['Loei'] },
  { name: 'หนองบัวลำภู', lng: 102.4395, lat: 17.2218, aliases: ['Nong Bua Lamphu'] },
  { name: 'สระแก้ว', lng: 102.0728, lat: 13.8240, aliases: ['Sa Kaeo'] }
]

export const THAI_PROVINCES = CITY_COORDS.map(city => city.name)

const DAY_MASTER_TRAITS: Record<string, string> = {
  甲: 'Upright, ambitious, natural leader',
  乙: 'Gentle, resilient, adaptable',
  丙: 'Passionate, radiant, optimistic',
  丁: 'Meticulous, warm, patient',
  戊: 'Honest, steady, inclusive',
  己: 'Gentle, responsible, nurturing',
  庚: 'Resolute, decisive, principled',
  辛: 'Refined, precise, persistent',
  壬: 'Intelligent, dynamic, big-picture thinker',
  癸: 'Gentle, wise, highly adaptable'
}

const LUCKY_ATTRS: Record<ElementName, LuckyAttrs> = {
  Wood: { colors: ['Green', 'Teal'], direction: 'East' },
  Fire: { colors: ['Red', 'Purple'], direction: 'South' },
  Earth: { colors: ['Yellow', 'Brown'], direction: 'Center' },
  Metal: { colors: ['White', 'Gold'], direction: 'West' },
  Water: { colors: ['Black', 'Blue'], direction: 'North' }
}

const NAYIN_MAP: Record<string, string> = {
  甲子: '海中金',
  乙丑: '海中金',
  丙寅: '炉中火',
  丁卯: '炉中火',
  戊辰: '大林木',
  己巳: '大林木',
  庚午: '路旁土',
  辛未: '路旁土',
  壬申: '剑锋金',
  癸酉: '剑锋金',
  甲戌: '山头火',
  乙亥: '山头火',
  丙子: '涧下水',
  丁丑: '涧下水',
  戊寅: '城头土',
  己卯: '城头土',
  庚辰: '白蜡金',
  辛巳: '白蜡金',
  壬午: '杨柳木',
  癸未: '杨柳木',
  甲申: '泉中水',
  乙酉: '泉中水',
  丙戌: '屋上土',
  丁亥: '屋上土',
  戊子: '霹雳火',
  己丑: '霹雳火',
  庚寅: '松柏木',
  辛卯: '松柏木',
  壬辰: '长流水',
  癸巳: '长流水',
  甲午: '砂中金',
  乙未: '砂中金',
  丙申: '山下火',
  丁酉: '山下火',
  戊戌: '平地木',
  己亥: '平地木',
  庚子: '壁上土',
  辛丑: '壁上土',
  壬寅: '金箔金',
  癸卯: '金箔金',
  甲辰: '佛灯火',
  乙巳: '佛灯火',
  丙午: '天河水',
  丁未: '天河水',
  戊申: '大驿土',
  己酉: '大驿土',
  庚戌: '钗钏金',
  辛亥: '钗钏金',
  壬子: '桑柘木',
  癸丑: '桑柘木',
  甲寅: '大溪水',
  乙卯: '大溪水',
  丙辰: '沙中土',
  丁巳: '沙中土',
  戊午: '天上火',
  己未: '天上火',
  庚申: '石榴木',
  辛酉: '石榴木',
  壬戌: '大海水',
  癸亥: '大海水'
}

const BRANCH_ORDER: Record<string, number> = {
  子: 0,
  丑: 1,
  寅: 2,
  卯: 3,
  辰: 4,
  巳: 5,
  午: 6,
  未: 7,
  申: 8,
  酉: 9,
  戌: 10,
  亥: 11
}

const LIU_HE_MAP: Record<string, string> = {
  子丑: '土',
  寅亥: '木',
  卯戌: '火',
  辰酉: '金',
  巳申: '水',
  午未: '土'
}

const SAN_HE_GROUPS: Array<{ branches: [string, string, string], element: string }> = [
  { branches: ['申', '子', '辰'], element: '水' },
  { branches: ['亥', '卯', '未'], element: '木' },
  { branches: ['寅', '午', '戌'], element: '火' },
  { branches: ['巳', '酉', '丑'], element: '金' }
]

const LIU_CHONG_KEYS = new Set(['子午', '丑未', '寅申', '卯酉', '辰戌', '巳亥'])
const LIU_HAI_KEYS = new Set(['子未', '丑午', '寅巳', '卯辰', '申亥', '酉戌'])
const XING_PAIR_KEYS = new Set(['子卯', '寅巳', '巳申', '申寅', '丑未', '未戌', '戌丑'])
const SELF_XING_BRANCHES = new Set(['辰', '午', '酉', '亥'])

const SOLAR_TERM_NAMES_24 = [
  '小寒',
  '大寒',
  '立春',
  '雨水',
  '惊蛰',
  '春分',
  '清明',
  '谷雨',
  '立夏',
  '小满',
  '芒种',
  '夏至',
  '小暑',
  '大暑',
  '立秋',
  '处暑',
  '白露',
  '秋分',
  '寒露',
  '霜降',
  '立冬',
  '小雪',
  '大雪',
  '冬至'
] as const

const MAJOR_SOLAR_TERMS = ['立春', '惊蛰', '清明', '立夏', '芒种', '小暑', '立秋', '白露', '寒露', '立冬', '大雪', '小寒'] as const

const solarTermCache: Record<number, Record<string, Date>> = {}

type SolarTermName = (typeof SOLAR_TERM_NAMES_24)[number]

interface LunarSolarTerm {
  toYmdHms: () => string
}

const earthPlanet = new planetposition.Planet(vsop87Bearth)

function mod(n: number, m: number) {
  return ((n % m) + m) % m
}

function stemAt(index: number) {
  return STEMS[mod(index, 10)] ?? '甲'
}

function branchAt(index: number) {
  return BRANCHES[mod(index, 12)] ?? '子'
}

function normalizeBranchPair(a: string, b: string) {
  const ai = BRANCH_ORDER[a] ?? 99
  const bi = BRANCH_ORDER[b] ?? 99
  return ai <= bi ? `${a}${b}` : `${b}${a}`
}

function uniqueSortedBranches(branches: string[]) {
  return Array.from(new Set(branches)).sort((a, b) => (BRANCH_ORDER[a] ?? 99) - (BRANCH_ORDER[b] ?? 99))
}

export function detectBranchCombinations(branches: string[]) {
  const interactions: string[] = []
  const uniques = uniqueSortedBranches(branches)

  for (let i = 0; i < uniques.length; i += 1) {
    for (let j = i + 1; j < uniques.length; j += 1) {
      const pair = normalizeBranchPair(uniques[i] || '', uniques[j] || '')
      const element = LIU_HE_MAP[pair]
      if (element) {
        interactions.push(`${pair} 六合${element}`)
      }
    }
  }

  for (const group of SAN_HE_GROUPS) {
    const ok = group.branches.every(branch => uniques.includes(branch))
    if (ok) {
      interactions.push(`${group.branches.join('')} 三合${group.element}`)
    }
  }

  return Array.from(new Set(interactions))
}

export function detectClashes(branches: string[]) {
  const interactions: string[] = []
  const uniques = uniqueSortedBranches(branches)
  const counts = branches.reduce<Record<string, number>>((acc, branch) => {
    acc[branch] = (acc[branch] || 0) + 1
    return acc
  }, {})

  for (let i = 0; i < uniques.length; i += 1) {
    for (let j = i + 1; j < uniques.length; j += 1) {
      const pair = normalizeBranchPair(uniques[i] || '', uniques[j] || '')
      if (LIU_CHONG_KEYS.has(pair)) {
        interactions.push(`${pair}冲`)
      }
      if (LIU_HAI_KEYS.has(pair)) {
        interactions.push(`${pair}害`)
      }
      if (XING_PAIR_KEYS.has(pair)) {
        interactions.push(`${pair}刑`)
      }
    }
  }

  if (uniques.includes('寅') && uniques.includes('巳') && uniques.includes('申')) {
    interactions.push('寅巳申 三刑')
  }
  if (uniques.includes('丑') && uniques.includes('未') && uniques.includes('戌')) {
    interactions.push('丑未戌 三刑')
  }

  for (const branch of SELF_XING_BRANCHES) {
    if ((counts[branch] || 0) >= 2) {
      interactions.push(`${branch}${branch}自刑`)
    }
  }

  return Array.from(new Set(interactions))
}

function stemElement(stemIndex: number): ElementName {
  const idx = Math.floor(mod(stemIndex, 10) / 2)
  return ELEMENTS[idx] as ElementName
}

function toDateTimeString(d: Date) {
  const y = d.getFullYear()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  const hh = String(d.getHours()).padStart(2, '0')
  const mm = String(d.getMinutes()).padStart(2, '0')
  return `${y}-${m}-${day} ${hh}:${mm}`
}

function ageToYearsMonths(age: number) {
  const years = Math.floor(age)
  const months = Math.round((age - years) * 12)

  if (months === 12) {
    return { years: years + 1, months: 0 }
  }

  return { years, months }
}

function buildFortuneCycleDisplay(cycles: FortuneCycle[], currentYear = new Date().getFullYear()): FortuneCycleDisplayResult {
  const rawCycles = cycles.map(cycle => ({ ...cycle }))
  let currentCycle: FortuneCycle | null = null
  let foundCurrent = false

  const displayCycles = rawCycles.map((cycle) => {
    const startAgeDetailed = ageToYearsMonths(cycle.ageStart)
    const endAgeDetailed = ageToYearsMonths(cycle.ageEnd)
    const displayAgeStart = Math.floor(cycle.ageStart)
    const displayAgeEnd = Math.floor(cycle.ageEnd)
    const yearRange = `${cycle.startYear}–${cycle.endYear}`
    const ageRange = `${displayAgeStart}–${displayAgeEnd}`
    const detailedAgeRange = `${startAgeDetailed.years}y ${startAgeDetailed.months}m – ${endAgeDetailed.years}y ${endAgeDetailed.months}m`
    const element = cycle.element.replace('/', ' / ')
    const label = `${cycle.pillar} • ${yearRange} • Age ${ageRange}`
    const isCurrent = !foundCurrent && currentYear >= cycle.startYear && currentYear < cycle.endYear

    if (isCurrent) {
      foundCurrent = true
      currentCycle = cycle
    }

    return {
      yearRange,
      ageRange,
      detailedAgeRange,
      pillar: cycle.pillar,
      element,
      label,
      displayAgeStart,
      displayAgeEnd,
      isCurrent
    }
  })

  return {
    rawCycles,
    displayCycles,
    currentCycle
  }
}

function radiansToMinutes(radians: number) {
  return (radians * 720) / Math.PI
}

function calculateTrueSolarOffsetMinutes(date: Date, longitude: number) {
  const longitudeCorrectionMinutes = (longitude - 120) * 4
  const jde = julian.DateToJDE(date)
  const equationOfTimeRadians = eqtime.e(jde, earthPlanet)
  const equationOfTimeMinutes = radiansToMinutes(equationOfTimeRadians)

  return longitudeCorrectionMinutes + equationOfTimeMinutes
}

export function calculateTrueSolarTime(date: Date, longitude: number) {
  const totalOffsetMinutes = calculateTrueSolarOffsetMinutes(date, longitude)
  return new Date(date.getTime() + totalOffsetMinutes * 60000)
}

function parseDateTime(date: string, time: string) {
  const [y, m, d] = date.split('-').map(Number)
  const [hh, mm] = time.split(':').map(Number)

  const safe = (value: number | undefined, fallback: number) => {
    return typeof value === 'number' && Number.isFinite(value) ? value : fallback
  }

  return {
    y: safe(y, 2000),
    m: safe(m, 1),
    d: safe(d, 1),
    hh: safe(hh, 0),
    mm: safe(mm, 0)
  }
}

function resolveCity(cityInput: string) {
  const key = cityInput.trim()

  const exact = CITY_COORDS.find((city) => {
    if (city.name === key) {
      return true
    }

    return (city.aliases || []).some(alias => alias.toLowerCase() === key.toLowerCase())
  })

  if (exact) {
    return { city: exact, matched: true }
  }

  const fuzzy = CITY_COORDS.find((city) => {
    if (city.name.includes(key) || key.includes(city.name)) {
      return true
    }

    return (city.aliases || []).some(alias => alias.toLowerCase().includes(key.toLowerCase()) || key.toLowerCase().includes(alias.toLowerCase()))
  })

  if (fuzzy) {
    return { city: fuzzy, matched: false }
  }

  return { city: CITY_COORDS[0] as CityCoord, matched: false }
}

function parseSolarDateTime(text: string) {
  const [datePart = '', timePart = '00:00:00'] = text.split(' ')
  const [year = 2000, month = 1, day = 1] = datePart.split('-').map(part => Number(part))
  const [hour = 0, minute = 0, second = 0] = timePart.split(':').map(part => Number(part))

  return new Date(year, month - 1, day, hour, minute, second, 0)
}

export function getSolarTerms(year: number): Record<string, Date> {
  const cached = solarTermCache[year]
  if (cached) {
    return Object.fromEntries(
      Object.entries(cached).map(([key, value]) => [key, new Date(value.getTime())])
    )
  }

  const lunar = Lunar.fromYmd(year, 1, 1)
  const jieQiTable = lunar.getJieQiTable() as Record<string, LunarSolarTerm | undefined>
  const terms: Record<string, Date> = {}

  for (const name of SOLAR_TERM_NAMES_24) {
    const item = jieQiTable[name]
    if (!item) {
      continue
    }

    terms[name] = parseSolarDateTime(item.toYmdHms())
  }

  solarTermCache[year] = terms

  return Object.fromEntries(
    Object.entries(terms).map(([key, value]) => [key, new Date(value.getTime())])
  )
}

function monthNumberBySolarTerm(date: Date) {
  const y = date.getFullYear()
  const prev = getSolarTerms(y - 1)
  const current = getSolarTerms(y)
  const next = getSolarTerms(y + 1)

  const monthBoundaryMap: Array<{ name: SolarTermName, month: number }> = [
    { name: '立春', month: 1 },
    { name: '惊蛰', month: 2 },
    { name: '清明', month: 3 },
    { name: '立夏', month: 4 },
    { name: '芒种', month: 5 },
    { name: '小暑', month: 6 },
    { name: '立秋', month: 7 },
    { name: '白露', month: 8 },
    { name: '寒露', month: 9 },
    { name: '立冬', month: 10 },
    { name: '大雪', month: 11 },
    { name: '小寒', month: 12 }
  ]

  const boundaries: Array<{ at: Date, month: number }> = [
    { at: prev['大雪'] || date, month: 11 },
    ...monthBoundaryMap
      .map((item) => {
        const at = current[item.name]
        return at ? { at, month: item.month } : null
      })
      .filter((item): item is { at: Date, month: number } => item !== null),
    { at: next['小寒'] || date, month: 12 }
  ].sort((a, b) => a.at.getTime() - b.at.getTime())

  let selectedMonth = boundaries[0]?.month ?? 12

  for (const boundary of boundaries) {
    if (date.getTime() >= boundary.at.getTime()) {
      selectedMonth = boundary.month
      continue
    }

    break
  }

  return selectedMonth
}

function computeJdn(year: number, month: number, day: number) {
  let y = year
  let m = month

  if (m <= 2) {
    y -= 1
    m += 12
  }

  const a = Math.floor(y / 100)
  const b = 2 - a + Math.floor(a / 4)

  return Math.floor(365.25 * (y + 4716)) + Math.floor(30.6001 * (m + 1)) + day + b - 1524
}

function hourBranchIndex(hour: number) {
  if (hour === 23 || hour === 0) {
    return 0
  }
  return Math.floor((hour + 1) / 2)
}

function tenGod(dayStemIndex: number, otherStemIndex: number) {
  const dWx = Math.floor(mod(dayStemIndex, 10) / 2)
  const oWx = Math.floor(mod(otherStemIndex, 10) / 2)
  const samePolarity = mod(dayStemIndex, 2) === mod(otherStemIndex, 2)
  const diff = mod(oWx - dWx, 5)

  if (diff === 0) return samePolarity ? '比肩' : '劫财'
  if (diff === 1) return samePolarity ? '食神' : '伤官'
  if (diff === 2) return samePolarity ? '偏财' : '正财'
  if (diff === 3) return samePolarity ? '七杀' : '正官'
  return samePolarity ? '偏印' : '正印'
}

function makePillar(label: string, stemIndex: number, branchIndex: number, dayStemIndex: number): Pillar {
  const stem = stemAt(stemIndex)
  const branch = branchAt(branchIndex)
  const jiaZi = `${stem}${branch}`
  const hidden = (HIDDEN_STEMS[branch] || []).map((item: StemWeight) => ({
    stem: stemAt(item.stemIndex),
    weight: item.weight
  }))

  return {
    label,
    stem,
    branch,
    hiddenStems: hidden,
    tenGod: tenGod(dayStemIndex, stemIndex),
    naYin: NAYIN_MAP[jiaZi] || 'N/A'
  }
}

function detectMissingElements(pillars: BaziResult['pillars']): ElementName[] {
  const presentElements = new Set<ElementName>()

  for (const pillar of Object.values(pillars)) {
    const stemIndex = STEMS.indexOf(pillar.stem as (typeof STEMS)[number])
    if (stemIndex >= 0) {
      presentElements.add(stemElement(stemIndex))
    }

    for (const hiddenStem of pillar.hiddenStems) {
      const hiddenStemIndex = STEMS.indexOf(hiddenStem.stem as (typeof STEMS)[number])
      if (hiddenStemIndex >= 0) {
        presentElements.add(stemElement(hiddenStemIndex))
      }
    }
  }

  return ELEMENTS.filter(element => !presentElements.has(element))
}

function emptyElementScores(): Record<ElementName, number> {
  return {
    Wood: 0,
    Fire: 0,
    Earth: 0,
    Metal: 0,
    Water: 0
  }
}

function adjustSeason(raw: Record<ElementName, number>, monthBranch: string): Record<ElementName, number> {
  const states = MONTH_BRANCH_ELEMENT_STATE[monthBranch] ?? DEFAULT_MONTH_BRANCH_STATE
  const adjusted = emptyElementScores()

  for (const element of ELEMENTS) {
    adjusted[element] = raw[element] * ELEMENT_STATE_WEIGHT[states[element]]
  }

  return adjusted
}

function hasRootInBranch(branchIndex: number, targetElement: ElementName) {
  const branch = branchAt(branchIndex)
  const hidden = HIDDEN_STEMS[branch] || []
  return hidden.some(stemWeight => stemElement(stemWeight.stemIndex) === targetElement)
}

function daysToBoundarySolarTerm(date: Date, direction: 'forward' | 'reverse') {
  const years = [date.getFullYear() - 1, date.getFullYear(), date.getFullYear() + 1]
  const terms = years
    .flatMap((year) => {
      const table = getSolarTerms(year)
      return MAJOR_SOLAR_TERMS
        .map(name => table[name])
        .filter((value): value is Date => value instanceof Date)
    })
    .sort((a, b) => a.getTime() - b.getTime())

  if (direction === 'forward') {
    const next = terms.find(t => t.getTime() > date.getTime()) || terms[terms.length - 1] || date
    return (next.getTime() - date.getTime()) / 86400000
  }

  const prev = [...terms].reverse().find(t => t.getTime() < date.getTime()) || terms[0] || date
  return (date.getTime() - prev.getTime()) / 86400000
}

export function calculateBazi(input: BaziInput): BaziResult {
  const resolved = resolveCity(input.city)
  const city = resolved.city
  const dt = parseDateTime(input.birthDate, input.birthTime)

  const localDate = new Date(dt.y, dt.m - 1, dt.d, dt.hh, dt.mm, 0, 0)
  const trueSolarDate = calculateTrueSolarTime(localDate, city.lng)
  const timeOffsetMinutes = (trueSolarDate.getTime() - localDate.getTime()) / 60000

  const currentYear = trueSolarDate.getFullYear()
  const liChun = getSolarTerms(currentYear)['立春'] || new Date(currentYear, 1, 4)
  const baziYear = trueSolarDate.getTime() < liChun.getTime() ? currentYear - 1 : currentYear

  const yearStemIndex = mod(baziYear - 4, 10)
  const yearBranchIndex = mod(baziYear - 4, 12)

  const baziMonth = monthNumberBySolarTerm(trueSolarDate)
  const monthBranchMap = [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 0, 1]
  const monthBranchIndex = monthBranchMap[baziMonth - 1] || 2

  const fiveTigerStart: Record<number, number> = {
    0: 2,
    5: 2,
    1: 4,
    6: 4,
    2: 6,
    7: 6,
    3: 8,
    8: 8,
    4: 0,
    9: 0
  }
  const monthStemIndex = mod((fiveTigerStart[yearStemIndex] || 0) + (baziMonth - 1), 10)

  const jdn = computeJdn(trueSolarDate.getFullYear(), trueSolarDate.getMonth() + 1, trueSolarDate.getDate())
  const delta = jdn - 2415021
  const dayStemIndex = mod(delta, 10)
  const dayBranchIndex = mod(delta + 10, 12)

  const hBranchIndex = hourBranchIndex(trueSolarDate.getHours())
  const fiveRatStart: Record<number, number> = {
    0: 0,
    5: 0,
    1: 2,
    6: 2,
    2: 4,
    7: 4,
    3: 6,
    8: 6,
    4: 8,
    9: 8
  }
  const hStemIndex = mod((fiveRatStart[dayStemIndex] || 0) + hBranchIndex, 10)

  const yearPillar = makePillar('Year', yearStemIndex, yearBranchIndex, dayStemIndex)
  const monthPillar = makePillar('Month', monthStemIndex, monthBranchIndex, dayStemIndex)
  const dayPillar = makePillar('Day', dayStemIndex, dayBranchIndex, dayStemIndex)
  const hourPillar = makePillar('Hour', hStemIndex, hBranchIndex, dayStemIndex)
  const pillars = {
    year: yearPillar,
    month: monthPillar,
    day: dayPillar,
    hour: hourPillar
  }

  const raw = emptyElementScores()

  const addStemScore = (stemIndex: number, value: number) => {
    raw[stemElement(stemIndex)] += value
  }

  const addHiddenStemScore = (branchIndex: number) => {
    const branch = branchAt(branchIndex)
    for (const hidden of HIDDEN_STEMS[branch] || []) {
      raw[stemElement(hidden.stemIndex)] += hidden.weight
    }
  }

  addStemScore(yearStemIndex, 100)
  addStemScore(monthStemIndex, 100)
  addStemScore(dayStemIndex, 100)
  addStemScore(hStemIndex, 100)

  addHiddenStemScore(yearBranchIndex)
  addHiddenStemScore(monthBranchIndex)
  addHiddenStemScore(dayBranchIndex)
  addHiddenStemScore(hBranchIndex)

  const dmElement = stemElement(dayStemIndex)
  const adjusted = adjustSeason(raw, branchAt(monthBranchIndex))

  const rootInYear = hasRootInBranch(yearBranchIndex, dmElement)
  const rootInMonth = hasRootInBranch(monthBranchIndex, dmElement)
  const rootInDay = hasRootInBranch(dayBranchIndex, dmElement)
  const rootInHour = hasRootInBranch(hBranchIndex, dmElement)

  const rootBonusRate = (rootInMonth ? 0.35 : 0)
    + (rootInDay ? 0.25 : 0)
    + (rootInHour ? 0.15 : 0)
    + (rootInYear ? 0.1 : 0)

  adjusted[dmElement] *= 1 + rootBonusRate

  const strongest = ELEMENTS.reduce((best, current) => (adjusted[current] > adjusted[best] ? current : best), ELEMENTS[0])
  const weakest = ELEMENTS.reduce((best, current) => (adjusted[current] < adjusted[best] ? current : best), ELEMENTS[0])

  const generateMap: Record<ElementName, ElementName> = {
    Wood: 'Fire',
    Fire: 'Earth',
    Earth: 'Metal',
    Metal: 'Water',
    Water: 'Wood'
  }
  const controlMap: Record<ElementName, ElementName> = {
    Wood: 'Earth',
    Fire: 'Metal',
    Earth: 'Water',
    Metal: 'Wood',
    Water: 'Fire'
  }

  const producedByMap: Record<ElementName, ElementName> = {
    Wood: 'Water',
    Fire: 'Wood',
    Earth: 'Fire',
    Metal: 'Earth',
    Water: 'Metal'
  }
  const controlledByMap: Record<ElementName, ElementName> = {
    Wood: 'Metal',
    Fire: 'Water',
    Earth: 'Wood',
    Metal: 'Fire',
    Water: 'Earth'
  }

  const allies = adjusted[dmElement] + adjusted[producedByMap[dmElement]]
  const opponents = adjusted[generateMap[dmElement]] + adjusted[controlMap[dmElement]] + adjusted[controlledByMap[dmElement]]

  let strength: 'strong' | 'weak' | 'balanced' = 'balanced'
  const ratio = Math.abs(allies - opponents) / Math.max(1, allies + opponents)
  const alliesDominant = allies > opponents
  let tier: 'balanced' | 'slightly strong' | 'slightly weak' | 'strong' | 'weak' | 'very strong' | 'very weak' = 'balanced'

  if (ratio < 0.05) {
    tier = 'balanced'
  } else if (ratio < 0.15) {
    tier = alliesDominant ? 'slightly strong' : 'slightly weak'
  } else if (ratio < 0.3) {
    tier = alliesDominant ? 'strong' : 'weak'
  } else {
    tier = alliesDominant ? 'very strong' : 'very weak'
  }

  strength = tier === 'balanced' ? 'balanced' : (tier.includes('strong') ? 'strong' : 'weak')

  const yongShen = strength === 'strong'
    ? [generateMap[dmElement], controlMap[dmElement], controlledByMap[dmElement]]
    : strength === 'weak'
      ? [producedByMap[dmElement], dmElement]
      : [dmElement, producedByMap[dmElement], generateMap[dmElement]]

  const jiShen = strength === 'strong'
    ? [producedByMap[dmElement], dmElement]
    : strength === 'weak'
      ? [generateMap[dmElement], controlMap[dmElement], controlledByMap[dmElement]]
      : [controlMap[dmElement], controlledByMap[dmElement]]

  const xiShen = yongShen.slice(0, 2)

  const yearIsYang = yearStemIndex % 2 === 0
  const direction: 'forward' | 'reverse' = (yearIsYang && input.gender === 'male') || (!yearIsYang && input.gender === 'female')
    ? 'forward'
    : 'reverse'

  const days = daysToBoundarySolarTerm(trueSolarDate, direction)
  const startAge = Number((days / 3).toFixed(1))
  const birthYear = trueSolarDate.getFullYear()
  const firstCycleStartYear = birthYear + Math.floor(startAge)

  const dirStep = direction === 'forward' ? 1 : -1
  const cycles = Array.from({ length: 8 }).map((_, idx) => {
    const step = idx + 1
    const cycleStemIndex = monthStemIndex + dirStep * step
    const cycleBranchIndex = monthBranchIndex + dirStep * step
    const stem = stemAt(cycleStemIndex)
    const branch = branchAt(cycleBranchIndex)
    const cycleStartAge = Number((startAge + idx * 10).toFixed(1))
    const cycleEndAge = Number((cycleStartAge + 10).toFixed(1))
    const cycleStartYear = firstCycleStartYear + idx * 10
    const cycleEndYear = cycleStartYear + 9
    const stemElementName = stemElement(cycleStemIndex)
    const branchElementName = BRANCH_ELEMENT_MAP[branch] || 'Earth'

    return {
      ageStart: cycleStartAge,
      ageEnd: cycleEndAge,
      startYear: cycleStartYear,
      endYear: cycleEndYear,
      pillar: `${stem}${branch}`,
      stem,
      branch,
      element: `${stemElementName}/${branchElementName}`
    }
  })
  const timeline = cycles.map(cycle => `${cycle.startYear}–${cycle.endYear}  ${cycle.pillar}`)
  const display = buildFortuneCycleDisplay(cycles)

  const monthGod = tenGod(dayStemIndex, monthStemIndex)
  const patternMap: Record<string, string> = {
    食神: '食神格',
    伤官: '伤官格',
    正官: '正官格',
    七杀: '七杀格',
    正印: '正印格',
    偏印: '偏印格',
    正财: '正财格',
    偏财: '偏财格'
  }

  const luckyBase = LUCKY_ATTRS[yongShen[0] || 'Wood']
  const branchSequence = [yearPillar.branch, monthPillar.branch, dayPillar.branch, hourPillar.branch]
  const branchInteractions = [...detectBranchCombinations(branchSequence), ...detectClashes(branchSequence)]

  return {
    birthInfo: {
      name: (input.name || '').trim() || 'N/A',
      city: input.city,
      lng: city.lng,
      lat: city.lat,
      localDateTime: toDateTimeString(localDate),
      trueSolarDateTime: toDateTimeString(trueSolarDate),
      timeOffsetMinutes: Number(timeOffsetMinutes.toFixed(1)),
      cityMatched: resolved.matched,
      cityMatchedName: city.name
    },
    pillars: {
      ...pillars
    },
    fiveElements: {
      raw,
      adjusted,
      strongest,
      weakest,
      missing: detectMissingElements(pillars)
    },
    dayMaster: {
      stem: dayPillar.stem,
      element: dmElement,
      strength,
      personality: DAY_MASTER_TRAITS[dayPillar.stem] || 'Balanced and adaptive personality.',
      pattern: patternMap[monthGod] || `${monthGod}格`
    },
    favorable: {
      yongShen,
      xiShen,
      jiShen,
      luckyColors: luckyBase.colors,
      luckyDirection: luckyBase.direction
    },
    majorFortuneCycles: {
      direction,
      startAge,
      cycles,
      timeline,
      display
    },
    branchInteractions
  }
}
