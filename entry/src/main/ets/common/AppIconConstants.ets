/**
 * 应用图标常量系统
 * 基于 tubiao 文件夹的图标资源
 * 统一管理所有图标引用
 */

// 图标尺寸常量
export class IconSize {
  static readonly XS = 12;
  static readonly SM = 16;
  static readonly MD = 20;
  static readonly LG = 24;
  static readonly XL = 28;
  static readonly XXL = 32;
  static readonly XXXL = 40;
}

/**
 * 应用图标常量
 * 所有图标资源路径都基于 entry/src/main/resources/base/media/
 */
export class AppIconConstants {
  // ========== 底栏导航图标 ==========
  static readonly TAB_HOME = $r('app.media.首页');
  static readonly TAB_HOME_ACTIVE = $r('app.media.首页');
  static readonly TAB_ITEMS = $r('app.media.物品');
  static readonly TAB_ITEMS_ACTIVE = $r('app.media.物品');
  static readonly TAB_ADD = $r('app.media.添加');
  static readonly TAB_ADD_ACTIVE = $r('app.media.添加');
  static readonly TAB_STATS = $r('app.media.统计');
  static readonly TAB_STATS_ACTIVE = $r('app.media.统计分析');
  static readonly TAB_PROFILE = $r('app.media.我的');
  static readonly TAB_PROFILE_ACTIVE = $r('app.media.我的');

  // ========== 底栏 logo 图标 ==========
  static readonly TAB_HOME_LOGO = $r('app.media.首页');
  static readonly TAB_ITEMS_LOGO = $r('app.media.物品');
  static readonly TAB_ADD_LOGO = $r('app.media.添加');
  static readonly TAB_STATS_LOGO = $r('app.media.统计分析');
  static readonly TAB_PROFILE_LOGO = $r('app.media.我的');

  // ========== 快捷操作图标 ==========
  static readonly QUICK_CAMERA = $r('app.media.拍照添加');
  static readonly QUICK_SEARCH = $r('app.media.查找物品');
  static readonly QUICK_LOCATION = $r('app.media.位置管理');
  static readonly QUICK_ORDER = $r('app.media.订单导入');

  // ========== 添加页面图标 ==========
  static readonly ADD_CAMERA = $r('app.media.拍照添加');
  static readonly ADD_PHOTO = $r('app.media.上传照片');
  static readonly ADD_RECOGNIZE = $r('app.media.实物识别');
  static readonly ADD_ORDER = $r('app.media.订单识别');
  static readonly ADD_RECEIPT = $r('app.media.拍摄小票');
  static readonly ADD_SCREENSHOT = $r('app.media.上传截图');

  // ========== 物品分类图标 ==========
  static readonly CATEGORY_FOOD = $r('app.media.食品');
  static readonly CATEGORY_DAILY = $r('app.media.日用品');
  static readonly CATEGORY_CLEANING = $r('app.media.清洁用品');
  static readonly CATEGORY_MEDICINE = $r('app.media.药品');
  static readonly CATEGORY_SKINCARE = $r('app.media.护肤品');
  static readonly CATEGORY_OTHER = $r('app.media.其他');

  // ========== 物品类型图标 ==========
  static readonly TYPE_FROZEN = $r('app.media.冷冻食品');
  static readonly TYPE_COSMETICS = $r('app.media.化妆品');
  static readonly TYPE_TOOLS = $r('app.media.化妆工具');
  static readonly TYPE_ORAL = $r('app.media.口腔护理');
  static readonly TYPE_DAIRY = $r('app.media.奶制品');
  static readonly TYPE_DRY = $r('app.media.干货');
  static readonly TYPE_SEAFOOD = $r('app.media.海鲜类');
  static readonly TYPE_GRAIN = $r('app.media.粮油米面');
  static readonly TYPE_MEAT = $r('app.media.肉类');
  static readonly TYPE_VEGETABLE = $r('app.media.蔬菜');
  static readonly TYPE_EGG = $r('app.media.蛋类');
  static readonly TYPE_SEASONING = $r('app.media.调料');
  static readonly TYPE_SOY = $r('app.media.豆制品');
  static readonly TYPE_BODY = $r('app.media.身体清洁');
  static readonly TYPE_GENERAL = $r('app.media.通用图标');
  static readonly TYPE_SNACK = $r('app.media.零食');

  // ========== 位置图标 ==========
  static readonly LOCATION_KITCHEN = $r('app.media.厨房');
  static readonly LOCATION_LIVING = $r('app.media.客厅');
  static readonly LOCATION_MASTER = $r('app.media.主卧');
  static readonly LOCATION_SECOND = $r('app.media.次卧');
  static readonly LOCATION_BATH = $r('app.media.卫生间');
  static readonly LOCATION_STORAGE = $r('app.media.储物室');

  // ========== 我的页面图标 ==========
  static readonly PROFILE_LOCATION = $r('app.media.位置管理');
  static readonly PROFILE_REMINDER = $r('app.media.提醒管理');
  static readonly PROFILE_EDIT = $r('app.media.编辑资料');
  static readonly PROFILE_SETTINGS = $r('app.media.设置');
  static readonly PROFILE_HELP = $r('app.media.帮助中心');
  static readonly PROFILE_LOGOUT = $r('app.media.退出');

  // ========== 提醒管理图标 ==========
  static readonly REMINDER_EXPIRY = $r('app.media.到期提醒');
  static readonly REMINDER_RESTOCK = $r('app.media.补货提醒');
  static readonly REMINDER_EDIT = $r('app.media.编辑');
  static readonly REMINDER_DELETE = $r('app.media.删除');

  // ========== 今日提醒图标 ==========
  static readonly ALERT_EXPIRING = $r('app.media.即将到期');
  static readonly ALERT_LOW_STOCK = $r('app.media.库存不足');

  // ========== 物品详情图标 ==========
  static readonly DETAIL_INFO = $r('app.media.基本信息');
  static readonly DETAIL_LOCATION = $r('app.media.位置');
  static readonly DETAIL_STOCK = $r('app.media.库存');
  static readonly DETAIL_DATE = $r('app.media.日期');
  static readonly DETAIL_PRICE = $r('app.media.价格');
  static readonly DETAIL_CONSUMPTION = $r('app.media.消耗速度');

  // ========== 密码图标 ==========
  static readonly PASSWORD_SHOW = $r('app.media.显示密码');
  static readonly PASSWORD_HIDE = $r('app.media.隐藏密码');

  // ========== 通用操作图标 ==========
  static readonly ICON_ADD = $r('app.media.加号');
  static readonly ICON_BACK = $r('app.media.返回');
  static readonly ICON_AVATAR = $r('app.media.头像');
  static readonly ICON_EMAIL = $r('app.media.邮箱');

  // ========== 通用图标（保留旧资源兼容） ==========
  static readonly ICON_BACK_OLD = $r('app.media.ic_back');
  static readonly ICON_ADD_OLD = $r('app.media.ic_add');
  static readonly ICON_CAMERA_OLD = $r('app.media.ic_camera');

  /**
   * 根据分类获取对应图标
   */
  static getCategoryIcon(category: string): Resource {
    const key = (category || '').toLowerCase();
    const map: Record<string, Resource> = {
      // 中文分类
      '食品': AppIconConstants.CATEGORY_FOOD,
      '日用品': AppIconConstants.CATEGORY_DAILY,
      '清洁用品': AppIconConstants.CATEGORY_CLEANING,
      '药品': AppIconConstants.CATEGORY_MEDICINE,
      '护肤品': AppIconConstants.CATEGORY_SKINCARE,
      '化妆品': AppIconConstants.CATEGORY_SKINCARE,
      '其他': AppIconConstants.CATEGORY_OTHER,
      // 英文分类
      'food': AppIconConstants.CATEGORY_FOOD,
      'daily': AppIconConstants.CATEGORY_DAILY,
      'cleaning': AppIconConstants.CATEGORY_CLEANING,
      'medicine': AppIconConstants.CATEGORY_MEDICINE,
      'skincare': AppIconConstants.CATEGORY_SKINCARE,
      'cosmetics': AppIconConstants.CATEGORY_SKINCARE,
      'other': AppIconConstants.CATEGORY_OTHER,
      'daily_use': AppIconConstants.CATEGORY_DAILY,
      'cosmetics': AppIconConstants.CATEGORY_SKINCARE
    };
    return map[key] || map[category] || AppIconConstants.CATEGORY_OTHER;
  }

  /**
   * 根据位置获取对应图标
   */
  static getLocationIcon(location: string): Resource {
    const map: Record<string, Resource> = {
      '厨房': AppIconConstants.LOCATION_KITCHEN,
      '客厅': AppIconConstants.LOCATION_LIVING,
      '主卧': AppIconConstants.LOCATION_MASTER,
      '次卧': AppIconConstants.LOCATION_SECOND,
      '卫生间': AppIconConstants.LOCATION_BATH,
      '浴室': AppIconConstants.LOCATION_BATH,
      '储物室': AppIconConstants.LOCATION_STORAGE
    };
    return map[location] || AppIconConstants.LOCATION_STORAGE;
  }
}
