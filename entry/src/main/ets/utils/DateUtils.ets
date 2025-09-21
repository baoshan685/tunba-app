// 日期工具函数

// 格式化日期
export function formatDate(date: Date | string, formatStr: string = 'yyyy-MM-dd'): string {
  const dateObj = typeof date === 'string' ? new Date(date) : date;
  return dateObj.toLocaleDateString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit'
  });
}

// 格式化相对时间
export function formatRelativeTime(date: Date | string): string {
  const dateObj = typeof date === 'string' ? new Date(date) : date;
  const now = new Date();
  const diffInDays = Math.floor((dateObj.getTime() - now.getTime()) / (1000 * 60 * 60 * 24));
  
  if (diffInDays < 0) {
    return `已过期 ${Math.abs(diffInDays)} 天`;
  } else if (diffInDays === 0) {
    return '今天到期';
  } else if (diffInDays === 1) {
    return '明天到期';
  } else if (diffInDays <= 7) {
    return `${diffInDays} 天后到期`;
  } else if (diffInDays <= 30) {
    const weeks = Math.floor(diffInDays / 7);
    return `${weeks} 周后到期`;
  } else if (diffInDays <= 365) {
    const months = Math.floor(diffInDays / 30);
    return `${months} 个月后到期`;
  } else {
    const years = Math.floor(diffInDays / 365);
    return `${years} 年后到期`;
  }
}

// 计算剩余天数
export function getDaysRemaining(date: Date | string): number {
  const dateObj = typeof date === 'string' ? new Date(date) : date;
  return Math.floor((dateObj.getTime() - new Date().getTime()) / (1000 * 60 * 60 * 24));
}

// 判断是否过期
export function isExpired(date: Date | string): boolean {
  return getDaysRemaining(date) < 0;
}

// 判断是否即将过期
export function isExpiringSoon(date: Date | string, warningDays: number = 7): boolean {
  const daysRemaining = getDaysRemaining(date);
  return daysRemaining >= 0 && daysRemaining <= warningDays;
}

// 格式化数量
export function formatQuantity(quantity: number, unit: string): string {
  if (quantity === 0) {
    return '已用完';
  }
  return `${quantity} ${unit}`;
}

// 格式化文件大小
export function formatFileSize(bytes: number): string {
  const sizes = ['B', 'KB', 'MB', 'GB'];
  if (bytes === 0) return '0 B';
  
  const i = Math.floor(Math.log(bytes) / Math.log(1024));
  return Math.round(bytes / Math.pow(1024, i) * 100) / 100 + ' ' + sizes[i];
}

// 生成短ID
export function generateShortId(): string {
  return Math.random().toString(36).substr(2, 9);
}

// 防抖函数
export function debounce<T extends (...args: Object[]) => Object>(
  func: T,
  wait: number
): (...args: Object[]) => void {
  let timeout: number | null = null;

  return (...args: Object[]) => {
    if (timeout) {
      clearTimeout(timeout);
    }

    timeout = setTimeout(() => {
      func(...args);
    }, wait);
  };
}

// 节流函数
export function throttle<T extends (...args: Object[]) => Object>(
  func: T,
  limit: number
): (...args: Object[]) => void {
  let inThrottle: boolean = false;

  return (...args: Object[]) => {
    if (!inThrottle) {
      func(...args);
      inThrottle = true;
      setTimeout(() => {
        inThrottle = false;
      }, limit);
    }
  };
}