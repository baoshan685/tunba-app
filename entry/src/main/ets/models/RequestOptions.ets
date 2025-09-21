import http from '@ohos.net.http';
import { HeaderOptions } from './HeaderOptions';

export interface RequestOptions {
  method: http.RequestMethod;
  header: HeaderOptions;
  connectTimeout: number;
  readTimeout: number;
  extraData?: string;
}