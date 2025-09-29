#!/usr/bin/env node

/**
 * 调试物品API数据获取脚本
 * 专门用于调试统计数据显示为0的问题
 */

import https from 'https';

// API配置
const API_BASE_URL = 'https://t.3i0.cn/api';

// 测试用认证令牌（需要替换为实际有效的令牌）
const TEST_TOKENS = [
    '', // 无令牌
    'Bearer invalid_token', // 无效令牌
    // 注意：这里需要添加一个有效的认证令牌才能测试
];

/**
 * 发送HTTP请求
 */
function makeRequest(url, options = {}) {
    return new Promise((resolve, reject) => {
        const urlObj = new URL(url);

        const requestOptions = {
            hostname: urlObj.hostname,
            port: urlObj.port || 443,
            path: urlObj.pathname + urlObj.search,
            method: options.method || 'GET',
            headers: {
                'User-Agent': 'HarmonyOS-Debug-Script/1.0',
                'Accept': 'application/json',
                'Content-Type': 'application/json',
                ...options.headers
            },
            timeout: 15000
        };

        const req = https.request(requestOptions, (res) => {
            let data = '';

            res.on('data', (chunk) => {
                data += chunk;
            });

            res.on('end', () => {
                resolve({
                    statusCode: res.statusCode,
                    statusMessage: res.statusMessage,
                    headers: res.headers,
                    data: data
                });
            });
        });

        req.on('error', (error) => {
            reject(error);
        });

        req.on('timeout', () => {
            req.destroy();
            reject(new Error('Request timeout'));
        });

        if (options.body) {
            req.write(options.body);
        }

        req.end();
    });
}

/**
 * 测试物品API端点
 */
async function testItemsAPI(token = '') {
    console.log(`\n🧪 测试物品API端点...`);
    console.log(`令牌状态: ${token ? '有令牌' : '无令牌'}`);

    const headers = {};
    if (token) {
        headers['Authorization'] = token;
    }

    try {
        const response = await makeRequest(`${API_BASE_URL}/items`, {
            method: 'GET',
            headers: headers
        });

        console.log(`状态码: ${response.statusCode} ${response.statusMessage}`);

        // 尝试解析响应数据
        try {
            const jsonData = JSON.parse(response.data);
            console.log('响应结构:', Object.keys(jsonData));

            if (jsonData.success !== undefined) {
                console.log(`API响应格式: success=${jsonData.success}`);

                if (jsonData.success && jsonData.data) {
                    console.log('数据字段类型:', typeof jsonData.data);

                    if (Array.isArray(jsonData.data)) {
                        console.log(`直接返回数组: ${jsonData.data.length} 个物品`);
                        analyzeItemsArray(jsonData.data);
                    } else if (jsonData.data.items) {
                        console.log(`嵌套items字段: ${jsonData.data.items.length} 个物品`);
                        analyzeItemsArray(jsonData.data.items);
                    } else {
                        console.log('数据结构异常，找不到物品数组');
                        console.log('可用字段:', Object.keys(jsonData.data));
                    }
                }
            } else {
                console.log('非标准API响应格式');
                if (Array.isArray(jsonData)) {
                    console.log(`直接数组响应: ${jsonData.length} 个物品`);
                    analyzeItemsArray(jsonData);
                } else if (jsonData.items) {
                    console.log(`items字段响应: ${jsonData.items.length} 个物品`);
                    analyzeItemsArray(jsonData.items);
                } else {
                    console.log('响应数据结构:', Object.keys(jsonData));
                }
            }

            return {
                success: response.statusCode === 200,
                statusCode: response.statusCode,
                data: jsonData
            };

        } catch (parseError) {
            console.log('JSON解析失败，原始响应:');
            console.log(response.data.substring(0, 500) + '...');

            return {
                success: false,
                statusCode: response.statusCode,
                error: 'JSON解析失败'
            };
        }

    } catch (error) {
        console.log(`请求失败: ${error.message}`);
        return {
            success: false,
            error: error.message
        };
    }
}

/**
 * 分析物品数组
 */
function analyzeItemsArray(items) {
    if (!Array.isArray(items) || items.length === 0) {
        console.log('⚠️ 物品数组为空或无效');
        return;
    }

    console.log(`\n📊 物品数组分析 (${items.length} 个物品):`);

    // 分析第一个物品的结构
    const firstItem = items[0];
    console.log('第一个物品结构:', Object.keys(firstItem));

    // 统计各个字段的出现情况
    const fieldStats = {};
    items.forEach(item => {
        Object.keys(item).forEach(field => {
            fieldStats[field] = (fieldStats[field] || 0) + 1;
        });
    });

    console.log('\n字段统计:');
    Object.entries(fieldStats)
        .sort((a, b) => b[1] - a[1])
        .forEach(([field, count]) => {
            console.log(`  ${field}: ${count}/${items.length} (${Math.round(count/items.length*100)}%)`);
        });

    // 检查关键字段
    const criticalFields = ['id', 'name', 'category', 'status', 'createdAt'];
    console.log('\n关键字段检查:');
    criticalFields.forEach(field => {
        const hasField = fieldStats[field] === items.length;
        console.log(`  ${field}: ${hasField ? '✅' : '❌'} (${fieldStats[field] || 0}/${items.length})`);
    });

    // 状态统计
    const statusStats = {};
    items.forEach(item => {
        const status = item.status || 'unknown';
        statusStats[status] = (statusStats[status] || 0) + 1;
    });

    console.log('\n状态分布:');
    Object.entries(statusStats).forEach(([status, count]) => {
        console.log(`  ${status}: ${count} (${Math.round(count/items.length*100)}%)`);
    });

    // 分类统计
    const categoryStats = {};
    items.forEach(item => {
        const category = item.category || 'unknown';
        categoryStats[category] = (categoryStats[category] || 0) + 1;
    });

    console.log('\n分类分布:');
    Object.entries(categoryStats).forEach(([category, count]) => {
        console.log(`  ${category}: ${count} (${Math.round(count/items.length*100)}%)`);
    });
}

/**
 * 测试用户认证（需要有效的登录凭据）
 */
async function testAuthentication() {
    console.log('\n🔐 测试用户认证...');

    // 尝试使用演示账号登录（如果存在）
    const testCredentials = [
        { email: 'demo@example.com', password: 'demo123' },
        { email: 'test@example.com', password: 'test123' },
        { email: 'admin@example.com', password: 'admin123' }
    ];

    for (const creds of testCredentials) {
        try {
            console.log(`\n尝试登录: ${creds.email}`);

            const response = await makeRequest(`${API_BASE_URL}/auth/login`, {
                method: 'POST',
                body: JSON.stringify(creds)
            });

            if (response.statusCode === 200) {
                const loginData = JSON.parse(response.data);
                if (loginData.success && loginData.data) {
                    console.log('✅ 登录成功!');
                    console.log(`用户: ${loginData.data.user?.username || '未知'}`);
                    console.log(`令牌: ${loginData.data.token?.substring(0, 20)}...`);

                    return {
                        success: true,
                        token: loginData.data.token,
                        user: loginData.data.user
                    };
                }
            } else {
                const errorData = JSON.parse(response.data);
                console.log(`❌ 登录失败: ${errorData.message || '未知错误'}`);
            }

        } catch (error) {
            console.log(`❌ 请求失败: ${error.message}`);
        }
    }

    console.log('\n⚠️ 所有测试账号都失败了');
    return { success: false };
}

/**
 * 主测试函数
 */
async function runDebugTests() {
    console.log('🔍 开始调试物品API数据获取问题...');
    console.log(`📡 API地址: ${API_BASE_URL}`);
    console.log('============================================================');

    let authToken = null;

    // 1. 尝试认证获取有效令牌
    const authResult = await testAuthentication();
    if (authResult.success) {
        authToken = authResult.token;
        console.log('\n🎉 获得有效认证令牌!');
    } else {
        console.log('\n⚠️ 无法获得有效认证令牌，将继续测试...');
    }

    // 2. 测试各种令牌状态
    console.log('\n\n📋 物品API测试结果:');

    // 无令牌测试
    console.log('\n--- 无令牌测试 ---');
    await testItemsAPI('');

    // 无效令牌测试
    console.log('\n--- 无效令牌测试 ---');
    await testItemsAPI('Bearer invalid_token');

    // 有效令牌测试（如果有的话）
    if (authToken) {
        console.log('\n--- 有效令牌测试 ---');
        await testItemsAPI(`Bearer ${authToken}`);
    }

    // 3. 结论和建议
    console.log('\n============================================================');
    console.log('📋 调试结论和建议:');

    if (authResult.success) {
        console.log('✅ 认证系统正常工作');
        console.log('✅ 可以获得有效认证令牌');
        console.log('🔧 检查HarmonyOS应用中的令牌存储和传递是否正确');
    } else {
        console.log('❌ 认证系统可能存在问题');
        console.log('🔧 建议：');
        console.log('   1. 检查后端是否有演示账号');
        console.log('   2. 确认认证端点是否正常工作');
        console.log('   3. 验证用户凭据是否正确');
    }

    console.log('\n📱 HarmonyOS应用检查建议：');
    console.log('   1. 检查AuthStore中的令牌存储');
    console.log('   2. 验证ItemStore中的令牌传递');
    console.log('   3. 确认API请求中包含正确的Authorization头');
    console.log('   4. 检查网络请求的错误处理');
    console.log('   5. 验证数据解析和状态映射逻辑');

    console.log('\n🔗 相关文件:');
    console.log('   - entry/src/main/ets/services/ApiService.ets');
    console.log('   - entry/src/main/ets/store/ItemStore.ets');
    console.log('   - entry/src/main/ets/store/AuthStore.ets');
    console.log('   - entry/src/main/ets/pages/Statistics.ets');
}

// 运行调试测试
runDebugTests().catch(console.error);