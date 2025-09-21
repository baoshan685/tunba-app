import http from '@ohos.net.http';

export interface CustomHttpRequestOptions {
  method: http.RequestMethod;
  header: Object;
  connectTimeout: number;
  readTimeout: number;
  extraData?: string;
}