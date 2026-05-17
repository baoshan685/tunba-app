/**
 * 应用图标常量系统
 * 基于 tubiao 文件夹的图标资源
 * 所有图标文件位于 media 根目录，使用前缀区分类型
 */

// 图标尺寸常量（独立导出，用于通用场景）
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
 * 文件命名格式: [前缀]_[名称].png
 */
export class AppIconConstants {
  // ========== 图标组件使用的尺寸常量 ==========
  static readonly ICON_SIZE_XS = 12;
  static readonly ICON_SIZE_SM = 16;
  static readonly ICON_SIZE_MD = 20;
  static readonly ICON_SIZE_LG = 24;
  static readonly ICON_SIZE_XL = 28;
  static readonly ICON_SIZE_XXL = 32;

  // ========== 底栏导航图标 (tb_ 前缀) ==========
  static readonly TAB_HOME = $r('app.media.tb_home');
  static readonly TAB_HOME_ACTIVE = $r('app.media.tb_home');
  static readonly TAB_ITEMS = $r('app.media.tb_items');
  static readonly TAB_ITEMS_ACTIVE = $r('app.media.tb_items');
  static readonly TAB_LIST = $r('app.media.tb_items');
  static readonly TAB_LIST_ACTIVE = $r('app.media.tb_items');
  static readonly TAB_ADD = $r('app.media.tb_add');
  static readonly TAB_ADD_ACTIVE = $r('app.media.tb_add');
  static readonly TAB_STATS = $r('app.media.tb_stats');
  static readonly TAB_STATS_ACTIVE = $r('app.media.tbl_stats');
  static readonly TAB_CHART = $r('app.media.tb_stats');
  static readonly TAB_CHART_ACTIVE = $r('app.media.tbl_stats');
  static readonly TAB_PROFILE = $r('app.media.tb_profile');
  static readonly TAB_PROFILE_ACTIVE = $r('app.media.tb_profile');

  // ========== 底栏 logo 图标 (tbl_ 前缀) ==========
  static readonly TAB_HOME_LOGO = $r('app.media.tbl_home');
  static readonly TAB_ITEMS_LOGO = $r('app.media.tbl_items');
  static readonly TAB_ADD_LOGO = $r('app.media.tbl_add');
  static readonly TAB_STATS_LOGO = $r('app.media.tbl_stats');
  static readonly TAB_PROFILE_LOGO = $r('app.media.tbl_profile');

  // ========== 快捷操作图标 (qa_ 前缀) ==========
  static readonly QUICK_CAMERA = $r('app.media.qa_camera');
  static readonly QUICK_SEARCH = $r('app.media.qa_search');
  static readonly QUICK_LOCATION = $r('app.media.qa_location');
  static readonly QUICK_ORDER = $r('app.media.qa_order');

  // ========== 添加页面图标 (add_ 前缀) ==========
  static readonly ADD_CAMERA = $r('app.media.add_camera');
  static readonly ADD_PHOTO = $r('app.media.add_upload_photo');
  static readonly ADD_RECOGNIZE = $r('app.media.add_recognize_item');
  static readonly ADD_ORDER = $r('app.media.add_recognize_order');
  static readonly ADD_RECEIPT = $r('app.media.add_scan_receipt');
  static readonly ADD_SCREENSHOT = $r('app.media.add_upload_screenshot');

  // ========== 物品分类图标 (cat_ 前缀) ==========
  static readonly CATEGORY_FOOD = $r('app.media.cat_food');
  static readonly CATEGORY_DAILY = $r('app.media.cat_daily');
  static readonly CATEGORY_CLEANING = $r('app.media.cat_cleaning');
  static readonly CATEGORY_MEDICINE = $r('app.media.cat_medicine');
  static readonly CATEGORY_SKINCARE = $r('app.media.cat_skincare');
  static readonly CATEGORY_OTHER = $r('app.media.cat_other');

  // ========== 物品类型图标 ==========
  static readonly TYPE_FROZEN = $r('app.media.ic_category_food');
  static readonly TYPE_COSMETICS = $r('app.media.cat_skincare');
  static readonly TYPE_TOOLS = $r('app.media.cat_daily');
  static readonly TYPE_ORAL = $r('app.media.cat_medicine');
  static readonly TYPE_DAIRY = $r('app.media.cat_food');
  static readonly TYPE_DRY = $r('app.media.cat_food');
  static readonly TYPE_SEAFOOD = $r('app.media.cat_food');
  static readonly TYPE_GRAIN = $r('app.media.cat_food');
  static readonly TYPE_MEAT = $r('app.media.cat_food');
  static readonly TYPE_VEGETABLE = $r('app.media.cat_food');
  static readonly TYPE_EGG = $r('app.media.cat_food');
  static readonly TYPE_SEASONING = $r('app.media.cat_food');
  static readonly TYPE_SOY = $r('app.media.cat_food');
  static readonly TYPE_BODY = $r('app.media.cat_cleaning');
  static readonly TYPE_GENERAL = $r('app.media.cat_other');
  static readonly TYPE_SNACK = $r('app.media.cat_food');

  // ========== 位置图标 (loc_ 前缀) ==========
  static readonly LOCATION_KITCHEN = $r('app.media.loc_kitchen');
  static readonly LOCATION_LIVING = $r('app.media.loc_living_room');
  static readonly LOCATION_MASTER = $r('app.media.loc_master_bedroom');
  static readonly LOCATION_SECOND = $r('app.media.loc_second_bedroom');
  static readonly LOCATION_BATH = $r('app.media.loc_bathroom');
  static readonly LOCATION_STORAGE = $r('app.media.loc_storage');

  // ========== 我的页面图标 (pf_ 前缀) ==========
  static readonly PROFILE_LOCATION = $r('app.media.pf_location');
  static readonly PROFILE_REMINDER = $r('app.media.pf_reminder');
  static readonly PROFILE_EDIT = $r('app.media.pf_edit');
  static readonly PROFILE_SETTINGS = $r('app.media.pf_settings');
  static readonly PROFILE_HELP = $r('app.media.pf_help');
  static readonly PROFILE_LOGOUT = $r('app.media.pf_logout');

  // ========== 提醒管理图标 (rm_ 前缀) ==========
  static readonly REMINDER_EXPIRY = $r('app.media.rm_expiry_alert');
  static readonly REMINDER_RESTOCK = $r('app.media.rm_restock_alert');
  static readonly REMINDER_EDIT = $r('app.media.rm_edit');
  static readonly REMINDER_DELETE = $r('app.media.rm_delete');

  // ========== 今日提醒图标 (alert_ 前缀) ==========
  static readonly ALERT_EXPIRING = $r('app.media.alert_expiring_soon');
  static readonly ALERT_EXPIRED = $r('app.media.alert_expiring_soon');
  static readonly ALERT_LOW_STOCK = $r('app.media.alert_low_stock');

  // ========== 物品详情图标 (detail_ 前缀) ==========
  static readonly DETAIL_INFO = $r('app.media.detail_info');
  static readonly DETAIL_LOCATION = $r('app.media.detail_location');
  static readonly DETAIL_STOCK = $r('app.media.detail_stock');
  static readonly DETAIL_DATE = $r('app.media.detail_date');
  static readonly DETAIL_PRICE = $r('app.media.detail_price');
  static readonly DETAIL_CONSUMPTION = $r('app.media.detail_consumption');
  static readonly DETAIL_CONSUME_ACTION = $r('app.media.detail_consume_action');
  static readonly DETAIL_EDIT_ACTION = $r('app.media.edit_action');
  static readonly DETAIL_CONSUMPTION_SPEED = $r('app.media.consumption_speed');

  // ========== 密码图标 (pwd_ 前缀) ==========
  static readonly PASSWORD_SHOW = $r('app.media.pwd_show');
  static readonly PASSWORD_HIDE = $r('app.media.pwd_hide');

  // ========== 通用操作图标 (ext_ 前缀) ==========
  static readonly ICON_ADD = $r('app.media.ic_add');
  static readonly ICON_ADD_NEW = $r('app.media.ic_add_new');
  static readonly ICON_ADD_CIRCLE = $r('app.media.ic_add_circle');
  static readonly ICON_BACK = $r('app.media.ext_back');
  static readonly ICON_ARROW_RIGHT = $r('app.media.ext_back');
  static readonly ICON_ARROW_DOWN = $r('app.media.dropdown_arrow');
  static readonly ICON_AVATAR = $r('app.media.ext_avatar');
  static readonly ICON_EMAIL = $r('app.media.ext_email');
  static readonly ICON_PASSWORD = $r('app.media.login_password');
  static readonly ICON_CALENDAR = $r('app.media.detail_date');
  static readonly ICON_CLOSE = $r('app.media.ic_clear');

  // ========== 其他常用图标（兼容性） ==========
  static readonly ICON_CAMERA = $r('app.media.qa_camera');
  static readonly ICON_GALLERY = $r('app.media.add_upload_photo');
  static readonly ICON_ERROR = $r('app.media.rm_delete');
  static readonly IMPORT_ICON = $r('app.media.add_recognize_order');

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
      'daily_use': AppIconConstants.CATEGORY_DAILY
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
