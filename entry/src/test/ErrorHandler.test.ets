/**
 * ErrorHandler 测试用例
 * 测试错误处理机制
 */

import { describe, it, expect } from '@ohos/hypium';
import { ErrorHandler, ErrorType } from '../main/ets/utils/ErrorHandler';

export default function errorHandlerTest() {
  describe('ErrorHandler', () => {

    describe('classifyError', () => {
      it('should classify network errors correctly', () => {
        const networkErrors = [
          'Network connection failed',
          'fetch failed',
          'ECONNREFUSED',
          '网络连接失败'
        ];

        networkErrors.forEach(error => {
          expect(ErrorHandler.classifyError(error)).toBe(ErrorType.NETWORK_ERROR);
        });
      });

      it('should classify auth errors correctly', () => {
        const authErrors = [
          '认证失败',
          '401 Unauthorized',
          'token expired',
          '未授权访问'
        ];

        authErrors.forEach(error => {
          expect(ErrorHandler.classifyError(error)).toBe(ErrorType.AUTH_ERROR);
        });
      });

      it('should classify timeout errors correctly', () => {
        const timeoutErrors = [
          '请求超时',
          'timeout occurred',
          'TIMEOUT_ERROR'
        ];

        timeoutErrors.forEach(error => {
          expect(ErrorHandler.classifyError(error)).toBe(ErrorType.TIMEOUT_ERROR);
        });
      });

      it('should classify API errors correctly', () => {
        const apiErrors = [
          'API server error',
          '500 Internal Server Error',
          '服务器暂时不可用'
        ];

        apiErrors.forEach(error => {
          expect(ErrorHandler.classifyError(error)).toBe(ErrorType.API_ERROR);
        });
      });

      it('should classify data errors correctly', () => {
        const dataErrors = [
          '数据格式错误',
          'JSON parse error',
          '解析失败'
        ];

        dataErrors.forEach(error => {
          expect(ErrorHandler.classifyError(error)).toBe(ErrorType.DATA_ERROR);
        });
      });

      it('should classify validation errors correctly', () => {
        const validationErrors = [
          '验证失败',
          '缺少必要字段',
          'invalid input'
        ];

        validationErrors.forEach(error => {
          expect(ErrorHandler.classifyError(error)).toBe(ErrorType.VALIDATION_ERROR);
        });
      });

      it('should classify unknown errors correctly', () => {
        const unknownErrors = [
          'random error message',
          'something went wrong',
          'unexpected issue'
        ];

        unknownErrors.forEach(error => {
          expect(ErrorHandler.classifyError(error)).toBe(ErrorType.UNKNOWN_ERROR);
        });
      });
    });

    describe('getUserMessage', () => {
      it('should return user-friendly messages for each error type', () => {
        const testMessage = 'test error message';

        expect(ErrorHandler.getUserMessage(ErrorType.NETWORK_ERROR, testMessage))
          .toBe('网络连接失败，请检查网络设置后重试');

        expect(ErrorHandler.getUserMessage(ErrorType.AUTH_ERROR, testMessage))
          .toBe('登录已过期，请重新登录');

        expect(ErrorHandler.getUserMessage(ErrorType.TIMEOUT_ERROR, testMessage))
          .toBe('请求超时，请稍后重试');

        expect(ErrorHandler.getUserMessage(ErrorType.API_ERROR, testMessage))
          .toBe('服务器暂时不可用，请稍后重试');

        expect(ErrorHandler.getUserMessage(ErrorType.DATA_ERROR, testMessage))
          .toBe('数据格式错误，请联系管理员');

        expect(ErrorHandler.getUserMessage(ErrorType.VALIDATION_ERROR, testMessage))
          .toBe('输入数据有误，请检查后重试');

        expect(ErrorHandler.getUserMessage(ErrorType.UNKNOWN_ERROR, testMessage))
          .toBe('操作失败，请重试');
      });
    });

    describe('createErrorInfo', () => {
      it('should create error info with correct structure', () => {
        const errorMessage = 'Test error message';
        const context = 'TestContext';

        const errorInfo = ErrorHandler.createErrorInfo(errorMessage, context);

        expect(errorInfo).toHaveProperty('type');
        expect(errorInfo).toHaveProperty('code');
        expect(errorInfo).toHaveProperty('message', errorMessage);
        expect(errorInfo).toHaveProperty('userMessage');
        expect(errorInfo).toHaveProperty('timestamp');
        expect(errorInfo).toHaveProperty('stack');

        expect(errorInfo.details).toEqual({ context });
        expect(typeof errorInfo.timestamp).toBe('string');
      });

      it('should handle Error objects', () => {
        const error = new Error('Test error');
        const errorInfo = ErrorHandler.createErrorInfo(error);

        expect(errorInfo.message).toBe('Test error');
        expect(errorInfo.stack).toBe(error.stack);
      });

      it('should handle string errors', () => {
        const errorMessage = 'String error message';
        const errorInfo = ErrorHandler.createErrorInfo(errorMessage);

        expect(errorInfo.message).toBe(errorMessage);
        expect(typeof errorInfo.stack).toBe('string');
      });
    });

    describe('handleError', () => {
      it('should return correct retry decisions', () => {
        // 网络错误应该重试
        const networkResult = ErrorHandler.handleError('network connection failed');
        expect(networkResult.shouldRetry).toBe(true);
        expect(networkResult.shouldLogout).toBe(false);

        // 超时错误应该重试
        const timeoutResult = ErrorHandler.handleError('request timeout');
        expect(timeoutResult.shouldRetry).toBe(true);
        expect(timeoutResult.shouldLogout).toBe(false);

        // API错误应该重试
        const apiResult = ErrorHandler.handleError('500 server error');
        expect(apiResult.shouldRetry).toBe(true);
        expect(apiResult.shouldLogout).toBe(false);

        // 认证错误应该登出
        const authResult = ErrorHandler.handleError('401 unauthorized');
        expect(authResult.shouldRetry).toBe(false);
        expect(authResult.shouldLogout).toBe(true);

        // 数据错误不应该重试
        const dataResult = ErrorHandler.handleError('invalid data format');
        expect(dataResult.shouldRetry).toBe(false);
        expect(dataResult.shouldLogout).toBe(false);
      });
    });

    describe('createUserToast', () => {
      it('should create toast with correct properties', () => {
        const errorMessage = 'Test error message';
        const toast = ErrorHandler.createUserToast(errorMessage);

        expect(toast).toHaveProperty('message');
        expect(toast).toHaveProperty('duration');
        expect(toast).toHaveProperty('isError', true);
        expect(typeof toast.message).toBe('string');
        expect(typeof toast.duration).toBe('number');
      });

      it('should have longer duration for network errors', () => {
        const networkToast = ErrorHandler.createUserToast('network connection failed');
        const generalToast = ErrorHandler.createUserToast('general error');

        expect(networkToast.duration).toBe(4000);
        expect(generalToast.duration).toBe(3000);
      });
    });

    describe('shouldNavigateToLogin', () => {
      it('should return true for auth errors', () => {
        const authErrors = [
          '401 unauthorized',
          '认证失败',
          'token expired'
        ];

        authErrors.forEach(error => {
          expect(ErrorHandler.shouldNavigateToLogin(error)).toBe(true);
        });
      });

      it('should return false for non-auth errors', () => {
        const nonAuthErrors = [
          'network error',
          'data error',
          'validation error'
        ];

        nonAuthErrors.forEach(error => {
          expect(ErrorHandler.shouldNavigateToLogin(error)).toBe(false);
        });
      });
    });

    describe('edge cases', () => {
      it('should handle empty error messages', () => {
        const errorInfo = ErrorHandler.createErrorInfo('');
        expect(errorInfo.type).toBe(ErrorType.UNKNOWN_ERROR);
        expect(errorInfo.userMessage).toBe('操作失败，请重试');
      });

      it('should handle null/undefined errors gracefully', () => {
        expect(() => {
          ErrorHandler.createErrorInfo(null as any);
        }).not.toThrow();

        expect(() => {
          ErrorHandler.createErrorInfo(undefined as any);
        }).not.toThrow();
      });

      it('should handle very long error messages', () => {
        const longMessage = 'a'.repeat(10000);
        const errorInfo = ErrorHandler.createErrorInfo(longMessage);
        expect(errorInfo.message).toBe(longMessage);
      });
    });
  });
}