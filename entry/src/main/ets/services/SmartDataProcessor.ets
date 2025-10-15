import { AIItem, AIOrderItem } from '../models/ApiModels';

// 消耗速度接口
export interface ConsumptionRate {
  unit: string;
  period: number;
  quantity: number;
}

/**
 * 智能数据处理和字段映射服务
 * 参考web端的智能数据处理逻辑
 */

// 消耗速度推荐
export class ConsumptionRateRecommendations {
  static readonly FOOD: ConsumptionRate = { unit: '天', period: 7, quantity: 1 };
  static readonly DAILY_SUPPLIES: ConsumptionRate = { unit: '月', period: 1, quantity: 1 };
  static readonly SKINCARE: ConsumptionRate = { unit: '月', period: 2, quantity: 1 };
  static readonly MEDICINE: ConsumptionRate = { unit: '天', period: 30, quantity: 1 };
  static readonly ELECTRONICS: ConsumptionRate = { unit: '年', period: 1, quantity: 1 };
  static readonly CLOTHING: ConsumptionRate = { unit: '季', period: 3, quantity: 1 };
  static readonly BOOKS: ConsumptionRate = { unit: '月', period: 6, quantity: 1 };
  static readonly OTHER: ConsumptionRate = { unit: '月', period: 3, quantity: 1 };
}

export interface ProcessedItemData {
  name: string;
  category: string;
  brand?: string;
  quantity: number;
  unit: string;
  price?: number;
  productionDate?: string;
  expiryDate?: string;
  purchaseDate: string;
  location: string;
  notes?: string;
  shelfLife?: number;
  shelfLifeUnit?: string;
  consumptionRate?: ConsumptionRate;
}

export class SmartDataProcessor {
  /**
   * 处理AI识别的单个物品数据
   */
  static processItemData(aiItem: AIItem | AIOrderItem): ProcessedItemData {
    console.log('开始处理AI识别数据:', JSON.stringify(aiItem));

    const processed: ProcessedItemData = {
      name: SmartDataProcessor.cleanItemName(aiItem.name),
      category: SmartDataProcessor.mapCategory(aiItem.category),
      brand: SmartDataProcessor.cleanBrand(aiItem.brand),
      quantity: SmartDataProcessor.normalizeQuantity(aiItem.quantity),
      unit: SmartDataProcessor.normalizeUnit(aiItem.unit),
      price: SmartDataProcessor.cleanPrice(aiItem.price),
      purchaseDate: new Date().toISOString().split('T')[0],
      location: SmartDataProcessor.recommendLocation(aiItem.category),
      shelfLife: undefined,
      shelfLifeUnit: undefined,
      consumptionRate: SmartDataProcessor.recommendConsumptionRate(aiItem.category)
    };

    // 处理AIOrderItem特有的字段
    if (aiItem && typeof aiItem === 'object' && (aiItem as AIOrderItem).productionDate !== undefined) {
      // 这是一个AIOrderItem
      const orderItem = aiItem as AIOrderItem;
      processed.shelfLife = orderItem.shelfLife;
      processed.shelfLifeUnit = SmartDataProcessor.convertShelfLifeUnit(orderItem.shelfLifeUnit);

      // 处理日期信息
      if (orderItem.productionDate) {
        processed.productionDate = SmartDataProcessor.parseDate(orderItem.productionDate);
      }

      if (orderItem.expiryDate) {
        processed.expiryDate = SmartDataProcessor.parseDate(orderItem.expiryDate);
      } else if (orderItem.productionDate && orderItem.shelfLife) {
        // 如果没有过期日期，但有生产日期和保质期，计算过期日期
        processed.expiryDate = SmartDataProcessor.calculateExpiryDate(
          processed.productionDate!,
          orderItem.shelfLife,
          processed.shelfLifeUnit
        );
      }
    }

    console.log('处理后的数据:', JSON.stringify(processed));
    return processed;
  }

  /**
   * 批量处理多个物品数据
   */
  static processMultiItemData(aiItems: (AIItem | AIOrderItem)[]): ProcessedItemData[] {
    return aiItems.map(item => SmartDataProcessor.processItemData(item));
  }

  /**
   * 清理物品名称
   */
  private static cleanItemName(name?: string): string {
    if (!name) return '未知物品';

    return name
      .trim()
      .replace(/^[《【"'"]+|[》】"'"]+$/g, '') // 移除书名号、方括号、引号
      .replace(/\s+/g, ' ') // 合并多个空格
      .substring(0, 50); // 限制长度
  }

  /**
   * 映射类别
   */
  private static mapCategory(category?: string): string {
    if (!category) return 'FOOD'; // 默认为食品

    const normalizedCategory = category.trim().toLowerCase();

    // 直接匹配
    if (SmartDataProcessor.matchesCategory(normalizedCategory)) {
      return SmartDataProcessor.matchesCategory(normalizedCategory);
    }

    // 模糊匹配
    const matchedCategory = SmartDataProcessor.fuzzyMatchCategory(normalizedCategory);
    if (matchedCategory) {
      return matchedCategory;
    }

    return 'FOOD'; // 默认类别
  }

  private static matchesCategory(category: string): string {
    switch (category) {
      case '食品':
      case 'food':
      case '食物':
      case '饮料':
      case '饮品':
        return 'FOOD';
      case '日用品':
      case 'daily':
      case '清洁用品':
        return 'DAILY_SUPPLIES';
      case '个护':
      case 'skincare':
      case '护肤品':
      case '化妆品':
        return 'SKINCARE';
      case '药品':
      case 'medicine':
        return 'MEDICINE';
      case '电子产品':
        return 'ELECTRONICS';
      case '服装':
        return 'CLOTHING';
      case '书籍':
        return 'BOOKS';
      case '其他':
      case 'other':
        return 'OTHER';
      default:
        return '';
    }
  }

  private static fuzzyMatchCategory(category: string): string {
    if (category.includes('食品') || category.includes('food')) {
      return 'FOOD';
    }
    if (category.includes('日') || category.includes('daily')) {
      return 'DAILY_SUPPLIES';
    }
    if (category.includes('护') || category.includes('skincare')) {
      return 'SKINCARE';
    }
    if (category.includes('药') || category.includes('medicine')) {
      return 'MEDICINE';
    }
    if (category.includes('电子')) {
      return 'ELECTRONICS';
    }
    if (category.includes('服')) {
      return 'CLOTHING';
    }
    if (category.includes('书')) {
      return 'BOOKS';
    }
    return '';
  }

  /**
   * 清理品牌名称
   */
  private static cleanBrand(brand?: string): string | undefined {
    if (!brand) return undefined;

    return brand
      .trim()
      .replace(/^[《【"'"]+|[》】"'"]+$/g, '')
      .replace(/\s+/g, ' ')
      .substring(0, 30);
  }

  /**
   * 标准化数量
   */
  private static normalizeQuantity(quantity?: number | string): number {
    if (!quantity) return 1;

    if (typeof quantity === 'number') {
      return Math.max(1, Math.round(quantity));
    }

    // 尝试从字符串中提取数字
    const num = parseFloat(quantity.toString().replace(/[^\d.]/g, ''));
    return isNaN(num) ? 1 : Math.max(1, Math.round(num));
  }

  /**
   * 标准化单位
   */
  private static normalizeUnit(unit?: string): string {
    if (!unit) return '个';

    const normalizedUnit = unit.trim();
    return SmartDataProcessor.mapUnit(normalizedUnit);
  }

  private static mapUnit(unit: string): string {
    switch (unit) {
      case '个': return '个';
      case '件': return '件';
      case '包': return '包';
      case '袋': return '袋';
      case '盒': return '盒';
      case '瓶': return '瓶';
      case '罐': return '罐';
      case '支': return '支';
      case '根': return '根';
      case '片': return '片';
      case '张': return '张';
      case '本': return '本';
      case '斤': return '斤';
      case '公斤': return 'kg';
      case '千克': return 'kg';
      case '克': return 'g';
      case '毫升': return 'ml';
      case '升': return 'L';
      case 'l': return 'L';
      default: return unit;
    }
  }

  /**
   * 清理价格
   */
  private static cleanPrice(price?: number | string): number | undefined {
    if (!price) return undefined;

    if (typeof price === 'number') {
      return Math.round(price * 100) / 100; // 保留两位小数
    }

    // 从字符串中提取价格
    const priceStr = price.toString()
      .replace(/[^0-9.]/g, '')
      .trim();

    const num = parseFloat(priceStr);
    return isNaN(num) ? undefined : Math.round(num * 100) / 100;
  }

  /**
   * 解析日期
   */
  private static parseDate(dateStr?: string): string | undefined {
    if (!dateStr) return undefined;

    try {
      // 尝试多种日期格式解析
      const date = new Date(dateStr);

      // 检查日期是否有效
      if (isNaN(date.getTime())) {
        // 尝试其他格式
        const formats = [
          /(\d{4})[年\-/](\d{1,2})[月\-/](\d{1,2})/, // 2024年1月15日
          /(\d{1,2})[月\-/](\d{1,2})[日\-/](\d{2,4})/, // 1月15日2024
          /(\d{4})(\d{2})(\d{2})/, // 20240115
        ];

        for (const format of formats) {
          const match = dateStr.match(format);
          if (match) {
            let year = parseInt(match[1]);
            let month = parseInt(match[2]);
            let day = parseInt(match[3]);

            // 处理两位数的年份
            if (year < 100) {
              year += 2000;
            }

            // 处理日月年的情况
            if (month > 12 && day <= 12) {
              const tempMonth = month;
              month = day;
              day = tempMonth;
            }

            const parsedDate = new Date(year, month - 1, day);
            if (!isNaN(parsedDate.getTime())) {
              return parsedDate.toISOString().split('T')[0];
            }
          }
        }

        return undefined;
      }

      // 确保日期不会太早或太晚
      const now = new Date();
      const minDate = new Date(now.getFullYear() - 10, 0, 1);
      const maxDate = new Date(now.getFullYear() + 10, 11, 31);

      if (date < minDate || date > maxDate) {
        return undefined;
      }

      return date.toISOString().split('T')[0];
    } catch (error) {
      console.error('日期解析失败:', error);
      return undefined;
    }
  }

  /**
   * 转换保质期单位
   */
  private static convertShelfLifeUnit(unit?: string): string | undefined {
    if (!unit) return undefined;

    return SmartDataProcessor.mapShelfLifeUnit(unit.trim());
  }

  private static mapShelfLifeUnit(unit: string): string {
    switch (unit) {
      case '年':
      case '岁':
        return 'years';
      case '月':
      case '个月':
        return 'months';
      case '天':
      case '日':
        return 'days';
      default:
        return unit;
    }
  }

  /**
   * 计算过期日期
   */
  private static calculateExpiryDate(
    productionDate: string,
    shelfLife: number,
    shelfLifeUnit?: string
  ): string {
    const production = new Date(productionDate);
    let expiryDate: Date;

    switch (shelfLifeUnit) {
      case 'years':
        expiryDate = new Date(production.getFullYear() + shelfLife, production.getMonth(), production.getDate());
        break;
      case 'months':
        expiryDate = new Date(production.getFullYear(), production.getMonth() + shelfLife, production.getDate());
        break;
      case 'days':
      default:
        expiryDate = new Date(production.getTime() + shelfLife * 24 * 60 * 60 * 1000);
        break;
    }

    return expiryDate.toISOString().split('T')[0];
  }

  /**
   * 推荐存放位置
   */
  private static recommendLocation(category?: string): string {
    const mappedCategory = SmartDataProcessor.mapCategory(category);
    return SmartDataProcessor.getLocationRecommendation(mappedCategory);
  }

  private static getLocationRecommendation(category: string): string {
    switch (category) {
      case 'FOOD':
        return '冰箱';
      case 'DAILY_SUPPLIES':
        return '卫生间';
      case 'SKINCARE':
        return '洗漱台';
      case 'MEDICINE':
        return '药箱';
      case 'ELECTRONICS':
        return '书房';
      case 'CLOTHING':
        return '衣柜';
      case 'BOOKS':
        return '书架';
      default:
        return '储物间';
    }
  }

  /**
   * 推荐消耗速度
   */
  private static recommendConsumptionRate(category?: string): ConsumptionRate {
    const mappedCategory = SmartDataProcessor.mapCategory(category);
    return SmartDataProcessor.getConsumptionRateRecommendation(mappedCategory);
  }

  private static getConsumptionRateRecommendation(category: string): ConsumptionRate {
    switch (category) {
      case 'FOOD':
        return ConsumptionRateRecommendations.FOOD;
      case 'DAILY_SUPPLIES':
        return ConsumptionRateRecommendations.DAILY_SUPPLIES;
      case 'SKINCARE':
        return ConsumptionRateRecommendations.SKINCARE;
      case 'MEDICINE':
        return ConsumptionRateRecommendations.MEDICINE;
      case 'ELECTRONICS':
        return ConsumptionRateRecommendations.ELECTRONICS;
      case 'CLOTHING':
        return ConsumptionRateRecommendations.CLOTHING;
      case 'BOOKS':
        return ConsumptionRateRecommendations.BOOKS;
      default:
        return ConsumptionRateRecommendations.OTHER;
    }
  }

  /**
   * 验证处理后的数据
   */
  static validateProcessedData(data: ProcessedItemData): ValidationResult {
    const errors: string[] = [];

    if (!data.name || data.name.trim().length === 0) {
      errors.push('物品名称不能为空');
    }

    if (data.quantity <= 0) {
      errors.push('数量必须大于0');
    }

    if (data.price !== undefined && data.price < 0) {
      errors.push('价格不能为负数');
    }

    if (data.productionDate && data.expiryDate) {
      const production = new Date(data.productionDate);
      const expiry = new Date(data.expiryDate);

      if (production >= expiry) {
        errors.push('生产日期不能晚于过期日期');
      }
    }

    return new ValidationResult(errors.length === 0, errors);
  }
}

// 验证结果类
export class ValidationResult {
  public readonly isValid: boolean;
  public readonly errors: string[];

  constructor(isValid: boolean, errors: string[]) {
    this.isValid = isValid;
    this.errors = errors;
  }
}