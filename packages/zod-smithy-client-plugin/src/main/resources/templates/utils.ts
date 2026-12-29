import type { AxiosResponse } from 'axios';

export interface RawResponse {
  body: unknown;
  headers: Record<string, string>;
  statusCode: number;
}

function normalizeHeaders(headers: Record<string, string>): Record<string, string> {
  return Object.fromEntries(Object.entries(headers).map(([key, value]) => [key.toLowerCase(), value]));
}

function isBodylessSuccess(status: number): boolean {
  return status === 204 || status === 205;
}

export function fromAxios(response: AxiosResponse): RawResponse {
  return {
    body: isBodylessSuccess(response.status) ? {} : response.data,
    headers: normalizeHeaders(response.headers as Record<string, string>),
    statusCode: response.status,
  };
}

export async function fromFetch(response: Response): Promise<RawResponse> {
  const headers: Record<string, string> = {};
  response.headers.forEach((value, key) => { headers[key.toLowerCase()] = value; });
  return {
    body: isBodylessSuccess(response.status) ? {} : await response.json(),
    headers,
    statusCode: response.status,
  };
}

export class ServiceError extends Error {
  readonly statusCode: number;
  readonly body: unknown;
  readonly operationName: string;
  readonly _kind: string;

  constructor(opts: {
    message: string;
    statusCode: number;
    body: unknown;
    operationName: string;
    _kind: string;
  }) {
    super(opts.message);
    this.name = 'ServiceError';
    this.statusCode = opts.statusCode;
    this.body = opts.body;
    this.operationName = opts.operationName;
    this._kind = opts._kind;
  }
}
