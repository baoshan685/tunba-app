#!/usr/bin/env node

/**
 * 测试用户注册和登录流程
 * 演示如何获得有效的认证令牌
 */

import https from 'https';

const API_BASE_URL = 'https://t.3i0.cn/api';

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
                'User-Agent': 'HarmonyOS-Test-Script/1.0',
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
 * 生成随机用户数据
 */
function generateUserData() {
    const randomNum = Math.floor(Math.random() * 10000);
    return {
        username: `testuser_${randomNum}`,
        email: `test${randomNum}@example.com`,
        password: 'test123456'
    };
}

/**
 * 测试完整注册登录流程
 */
async function testRegistrationAndLogin() {
    console.log('🔐 测试用户注册和登录流程...\n');

    try {
        // 1. 获取验证码
        console.log('1️⃣ 获取验证码...');
        const captchaResponse = await makeRequest(`${API_BASE_URL}/auth/captcha`);

        if (captchaResponse.statusCode === 200) {
            const captchaData = JSON.parse(captchaResponse.data);
            console.log('✅ 验证码获取成功');
            if (captchaData.data && captchaData.data.captchaId) {
                console.log(`验证码ID: ${captchaData.data.captchaId}`);
            }
            if (captchaData.data && captchaData.data.captchaImage) {
                console.log(`验证码: ${captchaData.data.captchaImage.substring(0, 50)}...`);
            }

            // 2. 注册新用户
            console.log('\n2️⃣ 注册新用户...');
            const userData = generateUserData();
            console.log(`用户名: ${userData.username}`);
            console.log(`邮箱: ${userData.email}`);

            const registerResponse = await makeRequest(`${API_BASE_URL}/auth/register`, {
                method: 'POST',
                body: JSON.stringify({
                    ...userData,
                    captcha: 'TEST', // 使用测试验证码
                    captchaId: captchaData.data.captchaId
                })
            });

            console.log(`注册响应状态: ${registerResponse.statusCode}`);

            if (registerResponse.statusCode === 200 || registerResponse.statusCode === 201) {
                const registerData = JSON.parse(registerResponse.data);
                console.log('✅ 注册成功!');
                console.log(`用户ID: ${registerData.data.user?.id}`);
                console.log(`用户名: ${registerData.data.user?.username}`);

                // 3. 登录获取令牌
                console.log('\n3️⃣ 登录获取认证令牌...');
                const loginResponse = await makeRequest(`${API_BASE_URL}/auth/login`, {
                    method: 'POST',
                    body: JSON.stringify({
                        email: userData.email,
                        password: userData.password
                    })
                });

                if (loginResponse.statusCode === 200) {
                    const loginData = JSON.parse(loginResponse.data);
                    console.log('✅ 登录成功!');
                    console.log(`用户: ${loginData.data.user.username}`);
                    console.log(`认证令牌: ${loginData.data.token.substring(0, 50)}...`);
                    console.log(`刷新令牌: ${loginData.data.refreshToken.substring(0, 30)}...`);

                    // 4. 使用令牌获取物品数据
                    console.log('\n4️⃣ 使用认证令牌获取物品数据...');
                    const itemsResponse = await makeRequest(`${API_BASE_URL}/items`, {
                        headers: {
                            'Authorization': `Bearer ${loginData.data.token}`
                        }
                    });

                    console.log(`物品API响应状态: ${itemsResponse.statusCode}`);

                    if (itemsResponse.statusCode === 200) {
                        const itemsData = JSON.parse(itemsResponse.data);
                        console.log('✅ 成功获取物品数据!');
                        console.log(`数据结构: success=${itemsData.success}`);

                        if (itemsData.success && itemsData.data) {
                            if (Array.isArray(itemsData.data)) {
                                console.log(`物品数量: ${itemsData.data.length}`);
                            } else if (itemsData.data.items) {
                                console.log(`物品数量: ${itemsData.data.items.length}`);
                            } else {
                                console.log('数据结构:', Object.keys(itemsData.data));
                            }
                        }

                        // 返回完整的认证信息供应用使用
                        return {
                            success: true,
                            user: loginData.data.user,
                            token: loginData.data.token,
                            refreshToken: loginData.data.refreshToken,
                            items: itemsData.data
                        };
                    } else {
                        console.log('❌ 获取物品数据失败');
                        const errorData = JSON.parse(itemsResponse.data);
                        console.log(`错误: ${errorData.message}`);
                    }
                } else {
                    console.log('❌ 登录失败');
                    const errorData = JSON.parse(loginResponse.data);
                    console.log(`错误: ${errorData.message}`);
                }
            } else {
                console.log('❌ 注册失败');
                const errorData = JSON.parse(registerResponse.data);
                console.log(`错误: ${errorData.message}`);
            }
        } else {
            console.log('❌ 验证码获取失败');
            console.log(`状态码: ${captchaResponse.statusCode}`);
        }

    } catch (error) {
        console.log(`❌ 测试过程中发生错误: ${error.message}`);
    }

    return { success: false };
}

/**
 * 主测试函数
 */
async function runTests() {
    console.log('🧪 开始测试用户认证和API数据获取...\n');

    const result = await testRegistrationAndLogin();

    console.log('\n============================================================');
    console.log('📋 测试结果总结:');

    if (result.success) {
        console.log('🎉 测试成功!');
        console.log('✅ 用户注册流程正常');
        console.log('✅ 用户登录流程正常');
        console.log('✅ 认证令牌获取成功');
        console.log('✅ 物品数据获取成功');

        console.log('\n💡 在HarmonyOS应用中配置认证信息:');
        console.log('1. 将以下用户信息保存到AuthStore:');
        console.log(`   用户ID: ${result.user.id}`);
        console.log(`   用户名: ${result.user.username}`);
        console.log(`   邮箱: ${result.user.email}`);
        console.log('\n2. 将认证令牌保存到存储:');
        console.log(`   认证令牌: ${result.token}`);
        console.log(`   刷新令牌: ${result.refreshToken}`);

    } else {
        console.log('❌ 测试失败');
        console.log('🔧 建议检查:');
        console.log('   1. 后端服务是否正常运行');
        console.log('   2. 认证相关API端点是否正常');
        console.log('   3. 数据库连接是否正常');
        console.log('   4. 用户注册功能是否启用');
    }
}

// 运行测试
runTests().catch(console.error);