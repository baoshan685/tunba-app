import localUnitTest from './LocalUnit.test';
import mediaServiceTest from './MediaService.test';
import errorHandlerTest from './ErrorHandler.test';

export default function testsuite() {
  console.info('=================== 开始运行测试套件 ===================');

  try {
    console.info('运行本地单元测试...');
    localUnitTest();
    console.info('本地单元测试完成');
  } catch (error) {
    console.error('本地单元测试失败:', error);
  }

  try {
    console.info('运行媒体服务测试...');
    mediaServiceTest();
    console.info('媒体服务测试完成');
  } catch (error) {
    console.error('媒体服务测试失败:', error);
  }

  try {
    console.info('运行错误处理测试...');
    errorHandlerTest();
    console.info('错误处理测试完成');
  } catch (error) {
    console.error('错误处理测试失败:', error);
  }

  console.info('=================== 测试套件运行完成 ===================');
}